# Всплывающая карточка «Claude Code ждёт ответа» в правом нижнем углу рабочего стола.
# Файл должен быть в UTF-8 с BOM, иначе Windows PowerShell 5.1 исказит кириллицу.
param([switch]$Show)

Add-Type -Namespace Native -Name User32 -MemberDefinition @'
[DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
[DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint processId);
'@

# Активно ли окно, в котором работает Claude Code (его процесс есть среди родителей хука).
function Test-DialogFocused {
    $foreground = [uint32]0
    [void][Native.User32]::GetWindowThreadProcessId([Native.User32]::GetForegroundWindow(), [ref]$foreground)
    return ($env:NOTIFY_HOST_PIDS -split ',') -contains "$foreground"
}

if (-not $Show) {
    # Цепочку родителей собираем здесь: у отдельного процесса с карточкой она уже разорвана.
    $ids = @()
    $id = $PID
    while ($id) {
        $process = Get-CimInstance Win32_Process -Filter "ProcessId=$id"
        # explorer.exe — это рабочий стол, а не окно диалога.
        if (-not $process -or $process.Name -eq 'explorer.exe') { break }
        $ids += $id
        $id = $process.ParentProcessId
    }
    $env:NOTIFY_HOST_PIDS = $ids -join ','

    if (-not (Test-DialogFocused)) {
        Start-Process powershell.exe -WindowStyle Hidden -ArgumentList "-NoProfile -STA -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Show"
    }
    exit
}

# Пока прошлая карточка не закрыта, новую не открываем.
$isNew = $false
$mutex = New-Object System.Threading.Mutex($true, 'CashTrackerClaudeNotify', [ref]$isNew)
if (-not $isNew) { exit }

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Width="420" SizeToContent="Height" WindowStyle="None" ResizeMode="NoResize"
        AllowsTransparency="True" Background="Transparent"
        Topmost="True" ShowInTaskbar="False" ShowActivated="False" Cursor="Hand"
        FontFamily="Segoe UI">
  <Border x:Name="Card" Margin="16" CornerRadius="14" Background="#1F1E1D"
          BorderBrush="#D97757" BorderThickness="2">
    <Border.Effect>
      <DropShadowEffect BlurRadius="20" ShadowDepth="4" Opacity="0.45"/>
    </Border.Effect>
    <Grid Margin="18">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="Auto"/>
        <ColumnDefinition Width="*"/>
      </Grid.ColumnDefinitions>
      <Border Width="48" Height="48" CornerRadius="24" Background="#D97757" VerticalAlignment="Top">
        <TextBlock Text="!" FontSize="28" FontWeight="Bold" Foreground="White"
                   HorizontalAlignment="Center" VerticalAlignment="Center"/>
      </Border>
      <StackPanel Grid.Column="1" Margin="14,0,0,0">
        <TextBlock Text="Claude Code" FontSize="18" FontWeight="SemiBold" Foreground="White"/>
        <TextBlock Text="Ждёт вашего ответа или разрешения" FontSize="14" Foreground="#E8E6E3"
                   TextWrapping="Wrap" Margin="0,4,0,0"/>
        <TextBlock Text="Нажмите, чтобы закрыть" FontSize="11" Foreground="#9C9A97" Margin="0,8,0,0"/>
      </StackPanel>
    </Grid>
  </Border>
</Window>
'@

$window = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))

$window.Add_Loaded({
    $area = [System.Windows.SystemParameters]::WorkArea
    $window.Left = $area.Right - $window.ActualWidth
    $window.Top = $area.Bottom - $window.ActualHeight

    $fade = New-Object System.Windows.Media.Animation.DoubleAnimation 0, 1, ([TimeSpan]::FromMilliseconds(300))
    $window.BeginAnimation([System.Windows.Window]::OpacityProperty, $fade)

    [System.Media.SystemSounds]::Exclamation.Play()
})
$window.Add_MouseLeftButtonUp({ $window.Close() })

# Вернулись в окно диалога — карточка больше не нужна.
$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(500)
$timer.Add_Tick({ if (Test-DialogFocused) { $timer.Stop(); $window.Close() } })
$timer.Start()

[void]$window.ShowDialog()
