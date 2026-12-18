# Starts the Trackmania server on Windows and copies its console log to stdout.
# On Windows the server writes its console to Logs\ConsoleLog.<pid>.txt instead of stdout,
# so AMP can't see it otherwise. All arguments are passed to TrackmaniaServer.exe.
$ErrorActionPreference = 'Stop'
$serverDir = $PSScriptRoot
$exe = Join-Path $serverDir 'TrackmaniaServer.exe'

function Say([string]$text) { [Console]::Out.WriteLine($text); [Console]::Out.Flush() }

# Re-quote arguments that contain spaces.
$argLine = ($args | Where-Object { "$_" -ne '' } | ForEach-Object {
    $a = "$_"
    if ($a -match '\s' -and $a -notmatch '^".*"$') { '"' + ($a -replace '"', '\"') + '"' } else { $a }
}) -join ' '

$server = Start-Process -FilePath $exe -ArgumentList $argLine -WorkingDirectory $serverDir -NoNewWindow -PassThru
$null = $server.Handle  # keeps ExitCode readable after exit
$logFile = Join-Path $serverDir ("Logs\ConsoleLog.{0}.txt" -f $server.Id)
$reader = $null

function Copy-Log {
    if (-not $script:reader -and (Test-Path -LiteralPath $logFile)) {
        $stream = New-Object IO.FileStream($logFile, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]'ReadWrite, Delete')
        $script:reader = New-Object IO.StreamReader($stream, [Text.Encoding]::UTF8)
    }
    if ($script:reader) {
        while ($null -ne ($line = $script:reader.ReadLine())) {
            # Drop the "[yyyy/MM/dd HH:mm:ss] " prefix so lines match the Linux console.
            Say ($line -replace '^\[\d{4}/\d\d/\d\d \d\d:\d\d:\d\d\] ', '')
        }
    }
}

$exitCode = 0
try {
    while (-not $server.HasExited) {
        Copy-Log
        Start-Sleep -Milliseconds 250
    }
    $exitCode = $server.ExitCode
}
finally {
    if (-not $server.HasExited) {
        # Stopped from AMP: give the server time to handle the same Ctrl+C, then end it.
        if (-not $server.WaitForExit(20000)) { Stop-Process -Id $server.Id -Force -ErrorAction SilentlyContinue }
    }
    Copy-Log
    if ($reader) { $reader.Dispose() }
}
exit $exitCode
