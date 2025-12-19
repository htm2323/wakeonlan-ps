# set mac address which PC you want to turn on from parameter
param(
    [parameter(mandatory=$true)]
    [string]$mac
)

# translate byte array
$macOnly = $mac -split '[:-]'
$macByteArray = $macOnly | ForEach-Object { [byte]"0x$_" }

# create magic packet (FF:FF:FF:FF:FF:FF + MAC address * 16 times)
[Byte[]] $magicPacket = (,0xFF * 6) + ($macByteArray * 16)

# send as UDP packet
$WakeUpTarget=[System.Net.IPAddress]::Broadcast;
$udpClient = New-Object System.Net.Sockets.UdpClient
$udpClient.Connect($WakeUpTarget, 9)
$udpClient.Send($magicPacket, $magicPacket.Length)
$udpClient.Close()

Write-Output "Sending magic packet to $($WakeUpTarget):9 with $macOnly"