param([string]$do, [string]$arg)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices;
public class W {
  [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr h, int i);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h, int x, int y, int w, int t, bool p);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  public struct R { public int l, t, r, b; }
}
"@
if ($do -eq 'shot') { $b = [Windows.Forms.SystemInformation]::VirtualScreen; $i = New-Object Drawing.Bitmap $b.Width, $b.Height; $g = [Drawing.Graphics]::FromImage($i); $g.CopyFromScreen($b.X, $b.Y, 0, 0, $i.Size); $c = [Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }; $o = New-Object Drawing.Imaging.EncoderParameters 1; $o.Param[0] = New-Object Drawing.Imaging.EncoderParameter ([Drawing.Imaging.Encoder]::Quality), ([long]72); $i.Save($arg, $c, $o); exit }
if ($do -eq 'mem') { $s = 0; $n = 0; Get-CimInstance Win32_PerfRawData_PerfProc_Process | Where-Object { $_.Name -match $arg } | ForEach-Object { $s += $_.WorkingSetPrivate; $n++ }; "{0} {1}" -f $n, [math]::Round($s / 1MB); exit }
$p = Get-Process 'Beyn ElGeimat' -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
if (!$p) { '{}'; exit }
$h = $p.MainWindowHandle; $a = $arg -split ','
switch ($do) {
  'min' { [W]::ShowWindow($h, 6) | Out-Null } 'restore' { [W]::ShowWindow($h, 9) | Out-Null } 'close' { $p.CloseMainWindow() | Out-Null }
  'move' { [W]::MoveWindow($h, $a[0], $a[1], $a[2], $a[3], $true) | Out-Null }
}
Start-Sleep -Milliseconds 500; $r = New-Object W+R; [W]::GetWindowRect($h, [ref]$r) | Out-Null
@{ title = $p.MainWindowTitle; top = (([W]::GetWindowLong($h, -20) -band 8) -ne 0); min = [W]::IsIconic($h); front = ([W]::GetForegroundWindow() -eq $h); rect = @($r.l, $r.t, ($r.r - $r.l), ($r.b - $r.t)); count = @(Get-Process 'Beyn ElGeimat').Count } | ConvertTo-Json -Compress
