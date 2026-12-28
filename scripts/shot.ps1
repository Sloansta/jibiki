# Opens a build of the app, does the steps, saves a picture of its window, then closes it.
# Steps go straight to that window, so the real mouse and keyboard are left alone:
#   click:x,y  double:x,y  move:x,y  drag:x,y,x2,y2  ctrl:67 (Ctrl+C)  type:text  key:13  scroll:-5  wait:500  snap:path  clip:text  size:w,h  paste (prints the clipboard)  cursor:label (prints the mouse shape)
param([string]$Exe, [string]$Out, [string[]]$AppArgs = @(), [int]$Wait = 3, [string]$Steps = '')
Add-Type -AssemblyName System.Drawing
Add-Type 'using System;using System.Runtime.InteropServices;public class Shot{[DllImport("user32.dll")]public static extern bool PrintWindow(IntPtr h,IntPtr d,uint f);[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,out R r);[DllImport("user32.dll")]public static extern bool PostMessageW(IntPtr h,uint m,IntPtr w,IntPtr l);[DllImport("user32.dll")]public static extern bool ClientToScreen(IntPtr h,ref P p);[DllImport("user32.dll")]public static extern bool MoveWindow(IntPtr h,int x,int y,int w,int t,bool r);[DllImport("user32.dll")]public static extern uint GetWindowThreadProcessId(IntPtr h,IntPtr p);[DllImport("kernel32.dll")]public static extern uint GetCurrentThreadId();[DllImport("user32.dll")]public static extern bool AttachThreadInput(uint a,uint b,bool on);[DllImport("user32.dll")]public static extern bool SetKeyboardState(byte[] k);public static void Ctrl(IntPtr h,int key){uint t=GetWindowThreadProcessId(h,IntPtr.Zero),me=GetCurrentThreadId();AttachThreadInput(me,t,true);var k=new byte[256];k[17]=k[162]=128;SetKeyboardState(k);PostMessageW(h,0x100,(IntPtr)key,(IntPtr)1);System.Threading.Thread.Sleep(200);SetKeyboardState(new byte[256]);AttachThreadInput(me,t,false);}[DllImport("user32.dll")]static extern IntPtr GetCursor();[DllImport("user32.dll")]static extern IntPtr SendMessageW(IntPtr h,uint m,IntPtr w,IntPtr l);[DllImport("user32.dll")]static extern IntPtr LoadCursorW(IntPtr i,IntPtr n);public static string Shape(IntPtr h){uint t=GetWindowThreadProcessId(h,IntPtr.Zero),me=GetCurrentThreadId();AttachThreadInput(me,t,true);SendMessageW(h,0x20,h,(IntPtr)0x2000001);var c=GetCursor();AttachThreadInput(me,t,false);return c==LoadCursorW(IntPtr.Zero,(IntPtr)32513)?"text":c==LoadCursorW(IntPtr.Zero,(IntPtr)32512)?"arrow":"other "+c;}public struct R{public int l,t,r,b;}public struct P{public int x,y;}}'
function Save-Window($path) {
    $r = New-Object Shot+R
    [void][Shot]::GetWindowRect($h, [ref]$r)
    $b = New-Object Drawing.Bitmap ($r.r - $r.l), ($r.b - $r.t)
    $g = [Drawing.Graphics]::FromImage($b); $dc = $g.GetHdc()
    [void][Shot]::PrintWindow($h, $dc, 2)
    $g.ReleaseHdc($dc); $b.Save($path)
}
function Send($m, $w, $l) { [void][Shot]::PostMessageW($h, $m, [IntPtr]$w, [IntPtr]$l) }
$start = @{ FilePath = $Exe; PassThru = $true }
if ($AppArgs.Count) { $start.ArgumentList = $AppArgs }
$p = Start-Process @start
Start-Sleep $Wait
if ($p.HasExited) { "exited early with code $($p.ExitCode)"; return }
$p.Refresh(); $h = $p.MainWindowHandle
foreach ($s in $Steps -split '\|' | Where-Object { $_ }) {
    $do, $what = $s -split ':', 2
    switch ($do) {
        'click' { $x, $y = $what -split ','; $l = ([int]$y -shl 16) -bor [int]$x; Send 0x200 0 $l; Start-Sleep -m 60; Send 0x201 1 $l; Start-Sleep -m 60; Send 0x202 0 $l }
        'double' { $x, $y = $what -split ','; $l = ([int]$y -shl 16) -bor [int]$x; Send 0x200 0 $l; Start-Sleep -m 60; 1..2 | ForEach-Object { Send 0x201 1 $l; Start-Sleep -m 40; Send 0x202 0 $l; Start-Sleep -m 40 } }
        'move' { $x, $y = $what -split ','; Send 0x200 0 (([int]$y -shl 16) -bor [int]$x) }
        'drag' {
            [int]$x, [int]$y, [int]$x2, [int]$y2 = $what -split ','
            Send 0x200 0 (($y -shl 16) -bor $x); Start-Sleep -m 60; Send 0x201 1 (($y -shl 16) -bor $x)
            1..12 | ForEach-Object { Start-Sleep -m 25; $l = (($y + [int](($y2 - $y) * $_ / 12)) -shl 16) -bor ($x + [int](($x2 - $x) * $_ / 12)); Send 0x200 1 $l }
            Start-Sleep -m 60; Send 0x202 0 $l
        }
        'ctrl' { [Shot]::Ctrl($h, [int]$what) }
        'type' { foreach ($c in $what.ToCharArray()) { Send 0x102 ([int]$c) 1; Start-Sleep -m 15 } }
        'key' { Send 0x100 ([int]$what) 1; Send 0x101 ([int]$what) 0xC0000001 }
        'scroll' { $q = New-Object Shot+P; $q.x = 650; $q.y = 450; [void][Shot]::ClientToScreen($h, [ref]$q); Send 0x200 0 ((450 -shl 16) -bor 650); Start-Sleep -m 80; 1..[math]::Abs([int]$what) | ForEach-Object { Send 0x20A ([math]::Sign([int]$what) * 120 * 65536) (($q.y -shl 16) -bor $q.x); Start-Sleep -m 20 } }
        'clip' { Set-Clipboard $what }
        'paste' { "clipboard: " + ((Get-Clipboard -Raw) -replace "`r?`n", ' / ') }
        'cursor' { "cursor at ${what}: " + [Shot]::Shape($h) }
        'size' { $x, $y = $what -split ','; [void][Shot]::MoveWindow($h, 60, 60, [int]$x, [int]$y, $true) }
        'wait' { Start-Sleep -m ([int]$what) }
        'snap' { Start-Sleep -m 350; Save-Window $what }
    }
    Start-Sleep -m 120
}
Start-Sleep -m 350
$p.Refresh()
if ($p.HasExited) { "died during the steps with code $($p.ExitCode)"; return }
"alive, $([math]::Round($p.WorkingSet64 / 1MB)) MB, $($p.TotalProcessorTime.TotalSeconds) s of CPU"
Save-Window $Out
Stop-Process -Id $p.Id
