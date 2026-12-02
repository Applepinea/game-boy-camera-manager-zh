using System;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Reflection;
using System.Text;
using System.Threading;

namespace GameBoyCameraManager
{
    /// <summary>
    /// 进程内只读静态文件服务：把嵌入在 exe 中的站点资源通过 127.0.0.1 提供给 WebView2。
    /// 必须使用回环地址，因为 Web Worker 无法在 file:// 下工作。
    /// </summary>
    internal sealed class EmbeddedServer : IDisposable
    {
        private const string ResourcePrefix = "site/";

        private static readonly Dictionary<string, string> MimeTypes =
            new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
            {
                { ".html", "text/html; charset=utf-8" },
                { ".htm",  "text/html; charset=utf-8" },
                { ".css",  "text/css; charset=utf-8" },
                { ".js",   "application/javascript; charset=utf-8" },
                { ".json", "application/json; charset=utf-8" },
                { ".png",  "image/png" },
                { ".jpg",  "image/jpeg" },
                { ".jpeg", "image/jpeg" },
                { ".gif",  "image/gif" },
                { ".svg",  "image/svg+xml" },
                { ".ico",  "image/x-icon" },
                { ".webp", "image/webp" },
                { ".txt",  "text/plain; charset=utf-8" },
                { ".woff", "font/woff" },
                { ".woff2","font/woff2" },
                { ".ttf",  "font/ttf" },
            };

        private readonly TcpListener _listener;
        private readonly Thread _thread;
        private readonly Dictionary<string, byte[]> _resources;
        private volatile bool _running = true;

        private EmbeddedServer(TcpListener listener, Dictionary<string, byte[]> resources)
        {
            _listener = listener;
            _resources = resources;
            _thread = new Thread(AcceptLoop) { IsBackground = true, Name = "GBCM-HTTP" };
            _thread.Start();
        }

        internal static EmbeddedServer Start(out int port)
        {
            Dictionary<string, byte[]> resources = LoadResources();
            if (resources.Count == 0)
                throw new InvalidOperationException("可执行文件内没有找到站点资源，请重新构建。");

            TcpListener listener = new TcpListener(IPAddress.Loopback, 0);
            listener.Start();
            port = ((IPEndPoint)listener.LocalEndpoint).Port;
            return new EmbeddedServer(listener, resources);
        }

        private static Dictionary<string, byte[]> LoadResources()
        {
            Dictionary<string, byte[]> result = new Dictionary<string, byte[]>(StringComparer.OrdinalIgnoreCase);
            Assembly assembly = Assembly.GetExecutingAssembly();
            foreach (string name in assembly.GetManifestResourceNames())
            {
                if (!name.StartsWith(ResourcePrefix, StringComparison.Ordinal)) continue;
                string path = name.Substring(ResourcePrefix.Length);
                using (Stream stream = assembly.GetManifestResourceStream(name))
                {
                    if (stream == null) continue;
                    byte[] buffer = new byte[stream.Length];
                    int read = 0;
                    while (read < buffer.Length)
                    {
                        int chunk = stream.Read(buffer, read, buffer.Length - read);
                        if (chunk <= 0) break;
                        read += chunk;
                    }
                    result[path] = buffer;
                }
            }
            return result;
        }

        private void AcceptLoop()
        {
            while (_running)
            {
                TcpClient client;
                try { client = _listener.AcceptTcpClient(); }
                catch (SocketException) { return; }
                catch (ObjectDisposedException) { return; }
                catch (InvalidOperationException) { return; }

                ThreadPool.QueueUserWorkItem(delegate { HandleClient(client); });
            }
        }

        private void HandleClient(TcpClient client)
        {
            using (client)
            {
                try
                {
                    client.ReceiveTimeout = 10000;
                    client.SendTimeout = 10000;
                    using (NetworkStream stream = client.GetStream())
                    {
                        string headerText = ReadHeaders(stream);
                        if (headerText == null) return;

                        string firstLine = headerText.Split('\n')[0].Trim();
                        string[] parts = firstLine.Split(' ');
                        if (parts.Length < 3 || (parts[0] != "GET" && parts[0] != "HEAD"))
                        {
                            WriteResponse(stream, "400 Bad Request", "text/plain; charset=utf-8",
                                Encoding.UTF8.GetBytes("Bad Request"), false);
                            return;
                        }

                        bool isHead = parts[0] == "HEAD";
                        string rawPath = parts[1];
                        int queryIndex = rawPath.IndexOf('?');
                        if (queryIndex >= 0) rawPath = rawPath.Substring(0, queryIndex);
                        rawPath = Uri.UnescapeDataString(rawPath).Replace('\\', '/').TrimStart('/');
                        if (rawPath.Length == 0) rawPath = "index.html";

                        byte[] body;
                        string mime;
                        string status;

                        if (rawPath.Contains(".."))
                        {
                            status = "403 Forbidden";
                            mime = "text/plain; charset=utf-8";
                            body = Encoding.UTF8.GetBytes("Forbidden");
                        }
                        else if (_resources.TryGetValue(rawPath, out body))
                        {
                            status = "200 OK";
                            mime = GuessMime(rawPath);
                        }
                        else
                        {
                            status = "404 Not Found";
                            mime = "text/plain; charset=utf-8";
                            body = Encoding.UTF8.GetBytes("Not Found");
                        }

                        WriteResponse(stream, status, mime, body, isHead);
                    }
                }
                catch (IOException) { }
                catch (SocketException) { }
                catch (ObjectDisposedException) { }
            }
        }

        private static string ReadHeaders(NetworkStream stream)
        {
            List<byte> bytes = new List<byte>(1024);
            int state = 0;
            while (state < 4)
            {
                int value = stream.ReadByte();
                if (value < 0) break;
                bytes.Add((byte)value);
                if ((state == 0 || state == 2) && value == 13) state++;
                else if ((state == 1 || state == 3) && value == 10) state++;
                else state = 0;
                if (bytes.Count > 32768) break;
            }
            if (bytes.Count == 0) return null;
            return Encoding.UTF8.GetString(bytes.ToArray());
        }

        private static string GuessMime(string path)
        {
            string extension = Path.GetExtension(path);
            string mime;
            if (extension != null && MimeTypes.TryGetValue(extension, out mime)) return mime;
            return "application/octet-stream";
        }

        private static void WriteResponse(NetworkStream stream, string status, string mime,
                                          byte[] body, bool headOnly)
        {
            string header = "HTTP/1.1 " + status + CRLF +
                            "Content-Type: " + mime + CRLF +
                            "Content-Length: " + body.Length + CRLF +
                            "Cache-Control: no-store" + CRLF +
                            "Connection: close" + CRLF +
                            "X-Content-Type-Options: nosniff" + CRLF + CRLF;
            byte[] headerBytes = Encoding.UTF8.GetBytes(header);
            stream.Write(headerBytes, 0, headerBytes.Length);
            if (!headOnly && body.Length > 0)
                stream.Write(body, 0, body.Length);
            stream.Flush();
        }

        private const string CRLF = "\r\n";

        public void Dispose()
        {
            _running = false;
            try { _listener.Stop(); } catch { }
        }
    }
}