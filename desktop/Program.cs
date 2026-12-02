using System;
using System.Drawing;
using System.IO;
using System.Windows.Forms;
using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.WinForms;

namespace GameBoyCameraManager
{
    /// <summary>
    /// Game Boy Camera 管理器的独立桌面外壳。
    /// 站点资源以嵌入资源形式打包进 exe，由进程内 HTTP 服务提供给 WebView2，
    /// 因此不需要外部浏览器、不需要 start.bat、不需要联网。
    /// </summary>
    internal static class Program
    {
        internal const string AppTitle = "Game Boy Camera 管理器";

        [STAThread]
        private static void Main(string[] args)
        {
            // 自检模式：启动内置 HTTP 服务并输出端口，供自动化测试验证资源打包。
            if (args != null && args.Length > 0 && args[0] == "--selftest")
            {
                int selfPort = 0;
                EmbeddedServer selfServer = EmbeddedServer.Start(out selfPort);
                Console.WriteLine("PORT=" + selfPort);
                Console.Out.Flush();
                if (args.Length > 1 && args[1] == "--hold")
                    System.Threading.Thread.Sleep(System.Threading.Timeout.Infinite);
                selfServer.Dispose();
                return;
            }

            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);

            bool hasRuntime = false;
            try
            {
                string version = CoreWebView2Environment.GetAvailableBrowserVersionString();
                hasRuntime = !string.IsNullOrEmpty(version);
            }
            catch { hasRuntime = false; }

            if (!hasRuntime)
            {
                MessageBox.Show(
                    "未检测到 Microsoft Edge WebView2 运行时。" + Environment.NewLine + Environment.NewLine +
                    "请先安装 WebView2 Runtime（Windows 11 通常已自带）：" + Environment.NewLine +
                    "https://developer.microsoft.com/microsoft-edge/webview2/" + Environment.NewLine + Environment.NewLine +
                    "安装完成后重新运行本程序。",
                    AppTitle, MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }

            int port = 0;
            EmbeddedServer server;
            try { server = EmbeddedServer.Start(out port); }
            catch (Exception ex)
            {
                MessageBox.Show("无法启动内置本地服务：" + ex.Message, AppTitle,
                    MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }

            try { Application.Run(new MainForm(port)); }
            finally { server.Dispose(); }
        }

        /// <summary>
        /// 每次启动使用独立的临时用户数据目录，避免与其他 WebView2 实例争用。
        /// </summary>
        internal static string CreateUserDataFolder()
        {
            string stamp = DateTime.Now.ToString("yyyyMMdd-HHmmss") + "-" +
                           System.Diagnostics.Process.GetCurrentProcess().Id;
            string[] candidates = new string[]
            {
                Path.Combine(Path.GetTempPath(), "GameBoyCameraManager", "WebView2-" + stamp),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                             "GameBoyCameraManager", "WebView2-" + stamp)
            };

            foreach (string candidate in candidates)
            {
                try
                {
                    Directory.CreateDirectory(candidate);
                    string probe = Path.Combine(candidate, ".write-test");
                    File.WriteAllText(probe, "ok");
                    File.Delete(probe);
                    return candidate;
                }
                catch { }
            }
            return candidates[candidates.Length - 1];
        }
    }

    internal sealed class MainForm : Form
    {
        private readonly int _port;
        private WebView2 _webView;
        private string _userDataFolder;

        internal MainForm(int port)
        {
            _port = port;
            Text = Program.AppTitle;
            StartPosition = FormStartPosition.CenterScreen;
            ClientSize = new Size(1100, 860);
            MinimumSize = new Size(880, 660);
            BackColor = Color.FromArgb(56, 53, 53);
            try { Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath); }
            catch { }

            _webView = new WebView2();
            _webView.Dock = DockStyle.Fill;
            Controls.Add(_webView);

            FormClosed += OnFormClosed;
            // 必须在窗口真正显示之后再初始化 WebView2，
            // 否则 EnsureCoreWebView2Async 会以 E_UNEXPECTED 失败。
            Shown += OnFormShown;
        }

        private async void OnFormShown(object sender, EventArgs e)
        {
            Shown -= OnFormShown;
            try
            {
                _webView.CreateControl();
                _userDataFolder = Program.CreateUserDataFolder();

                CoreWebView2Environment environment =
                    await CoreWebView2Environment.CreateAsync(null, _userDataFolder, null);
                await _webView.EnsureCoreWebView2Async(environment);

                CoreWebView2Settings settings = _webView.CoreWebView2.Settings;
                settings.AreDefaultContextMenusEnabled = true;
                settings.IsStatusBarEnabled = false;
                settings.AreDevToolsEnabled = false;
                settings.IsZoomControlEnabled = true;

                _webView.CoreWebView2.DownloadStarting += OnDownloadStarting;
                _webView.CoreWebView2.NewWindowRequested += OnNewWindowRequested;

                _webView.CoreWebView2.Navigate("http://127.0.0.1:" + _port + "/");
            }
            catch (Exception ex)
            {
                MessageBox.Show("无法初始化 WebView2 窗口：" + Environment.NewLine + ex.Message,
                    Program.AppTitle, MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }

        private void OnFormClosed(object sender, FormClosedEventArgs e)
        {
            if (!string.IsNullOrEmpty(_userDataFolder))
            {
                try { Directory.Delete(_userDataFolder, true); }
                catch { }
            }
        }

        private void OnDownloadStarting(object sender, CoreWebView2DownloadStartingEventArgs e)
        {
            CoreWebView2DownloadOperation operation = e.DownloadOperation;
            operation.StateChanged += delegate(object s, object args)
            {
                if (operation.State == CoreWebView2DownloadState.Interrupted)
                    MessageBox.Show("文件保存失败：" + operation.InterruptReason,
                        Program.AppTitle, MessageBoxButtons.OK, MessageBoxIcon.Warning);
            };
        }

        private void OnNewWindowRequested(object sender, CoreWebView2NewWindowRequestedEventArgs e)
        {
            // 外部链接（作者主页 / GitHub）交给系统默认浏览器打开
            e.Handled = true;
            try
            {
                System.Diagnostics.Process.Start(
                    new System.Diagnostics.ProcessStartInfo(e.Uri) { UseShellExecute = true });
            }
            catch { }
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing && _webView != null)
            {
                _webView.Dispose();
                _webView = null;
            }
            base.Dispose(disposing);
        }
    }
}
