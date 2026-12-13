# The ros2cs talker publishes to the ros2 CLI, and the ros2 CLI to the ros2cs listener.
# Usage: ros2cs_smoke_test.ps1 <colcon install dir> [<plugin directory of a standalone asset>], with the
# ROS 2 environment set up. With a plugin directory, the talker and the listener run as in Unity on
# Windows with a standalone asset: with that directory in PATH, and nothing of ROS 2, of pixi or of the
# tools of the runner (only Windows and .NET)
param([Parameter(Mandatory=$true)][string]$install, [string]$standalonePlugins)
$install = (Resolve-Path $install).Path
$examples = Join-Path $install "lib\ros2cs_examples\dotnet"
# The examples target .NET 6
$env:DOTNET_ROLL_FORWARD = "Major"
. (Join-Path $install "local_setup.ps1")

function Start-Logged([string]$file, [string]$arguments, [string]$log) {
    Start-Process -FilePath $file -ArgumentList $arguments -NoNewWindow -PassThru `
        -RedirectStandardOutput "$log.log" -RedirectStandardError "$log.err.log"
}
# Starts a ros2cs example, with the environment of a standalone asset if there is one
function Start-Ros2cs([string]$example, [string]$log) {
    if (-not $standalonePlugins) {
        return Start-Logged "dotnet" "`"$examples\$example.dll`"" $log
    }
    $dotnet = Split-Path (Get-Command dotnet).Source
    $keep = @('SystemRoot', 'windir', 'SystemDrive', 'ComSpec', 'PATHEXT', 'TEMP', 'TMP', 'USERPROFILE',
        'HOMEDRIVE', 'HOMEPATH', 'APPDATA', 'LOCALAPPDATA', 'ProgramData', 'ProgramFiles', 'ProgramFiles(x86)',
        'ProgramW6432', 'CommonProgramFiles', 'CommonProgramFiles(x86)', 'CommonProgramW6432', 'OS',
        'NUMBER_OF_PROCESSORS', 'PROCESSOR_ARCHITECTURE', 'COMPUTERNAME', 'USERNAME', 'USERDOMAIN',
        'DOTNET_ROOT', 'DOTNET_ROLL_FORWARD', 'ROS_LOCALHOST_ONLY', 'ROS_AUTOMATIC_DISCOVERY_RANGE')
    $saved = [Environment]::GetEnvironmentVariables('Process')
    try {
        foreach ($name in @($saved.Keys)) {
            if ($keep -notcontains $name) { [Environment]::SetEnvironmentVariable($name, $null, 'Process') }
        }
        $windows = $saved['SystemRoot']
        $path = "$((Resolve-Path $standalonePlugins).Path);$windows\system32;$windows;$windows\System32\Wbem;$dotnet"
        [Environment]::SetEnvironmentVariable('PATH', $path, 'Process')
        return Start-Logged (Join-Path $dotnet "dotnet.exe") "`"$examples\$example.dll`"" $log
    } finally {
        foreach ($name in @([Environment]::GetEnvironmentVariables('Process').Keys)) {
            [Environment]::SetEnvironmentVariable($name, $null, 'Process')
        }
        foreach ($name in $saved.Keys) { [Environment]::SetEnvironmentVariable($name, $saved[$name], 'Process') }
    }
}
function Wait-Or-Stop($process, [int]$seconds) {
    $process | Wait-Process -Timeout $seconds -ErrorAction SilentlyContinue
    if (-not $process.HasExited) { $process | Stop-Process -Force }
}

$talker = Start-Ros2cs "ros2cs_talker" "talker"
$echo = Start-Logged "ros2" "topic echo --once /chatter std_msgs/msg/String" "echo"
Wait-Or-Stop $echo 90
$talker | Stop-Process -Force

$listener = Start-Ros2cs "ros2cs_listener" "listener"
Start-Sleep -Seconds 5
$pub = Start-Logged "ros2" "topic pub -t 10 -r 2 /chatter std_msgs/msg/String `"{data: from_ros2_cli}`"" "pub"
Wait-Or-Stop $pub 90
Start-Sleep -Seconds 2
$listener | Stop-Process -Force

Write-Host "--- ros2cs talker"; Get-Content talker.log, talker.err.log | Select-String -NotMatch DEBUG | Select-Object -First 3
Write-Host "--- ros2 topic echo"; Get-Content echo.log, echo.err.log
Write-Host "--- ros2cs listener"; Get-Content listener.log, listener.err.log | Select-String -NotMatch DEBUG | Select-Object -First 5
$sent = Select-String -Path echo.log -Pattern "Hello World: " -Quiet
$heard = Select-String -Path listener.log -Pattern "I heard: \[from_ros2_cli\]" -Quiet
if (-not ($sent -and $heard)) { exit 1 }
