# The ros2cs talker publishes to the ros2 CLI, and the ros2 CLI to the ros2cs listener.
# Usage: ros2cs_smoke_test.ps1 <colcon install dir>, with the ROS 2 environment set up
param([Parameter(Mandatory=$true)][string]$install)
$install = (Resolve-Path $install).Path
$examples = Join-Path $install "lib\ros2cs_examples\dotnet"
# The examples target .NET 6
$env:DOTNET_ROLL_FORWARD = "Major"
. (Join-Path $install "local_setup.ps1")

function Start-Logged([string]$file, [string]$arguments, [string]$log) {
    Start-Process -FilePath $file -ArgumentList $arguments -NoNewWindow -PassThru `
        -RedirectStandardOutput "$log.log" -RedirectStandardError "$log.err.log"
}
function Wait-Or-Stop($process, [int]$seconds) {
    $process | Wait-Process -Timeout $seconds -ErrorAction SilentlyContinue
    if (-not $process.HasExited) { $process | Stop-Process -Force }
}

$talker = Start-Logged "dotnet" "`"$examples\ros2cs_talker.dll`"" "talker"
$echo = Start-Logged "ros2" "topic echo --once /chatter std_msgs/msg/String" "echo"
Wait-Or-Stop $echo 90
$talker | Stop-Process -Force

$listener = Start-Logged "dotnet" "`"$examples\ros2cs_listener.dll`"" "listener"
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
