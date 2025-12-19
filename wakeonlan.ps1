# set mac address which PC you want to turn on from parameter
param(
    [parameter(mandatory=$true)]
    [string]$mac
)

# check mac address
if ($mac -match '^([0-9A-Fa-f]{2}[:]){5}([0-9A-Fa-f]{2})$' -or
    $mac -match '^([0-9A-Fa-f]{2}[-]){5}([0-9A-Fa-f]{2})$'){
    $macOnly = $mac -split '[:-]'
}
elseif($mac -match '^[0-9A-Fa-f]{12}$'){
    $macOnly = $mac -split '(.{2})' | Where-Object { $_ }
}
else{
    Write-Error "$mac is invalid hardware address."
    exit 1
}

# translate byte array
$macByteArray = $macOnly | ForEach-Object { [byte]"0x$_" }

# create magic packet (FF:FF:FF:FF:FF:FF + MAC address * 16 times)
[Byte[]] $magicPacket = (,0xFF * 6) + ($macByteArray * 16)

# send as UDP packet
$WakeUpTarget=[System.Net.IPAddress]::Broadcast;
$udpClient = New-Object System.Net.Sockets.UdpClient
$udpClient.Connect($WakeUpTarget, 9)
$udpClient.Send($magicPacket, $magicPacket.Length) | Out-Null
$udpClient.Close()

# if success, output
$macFormatted = ($macOnly -join ':').ToUpper()
Write-Output "Sending magic packet to $($WakeUpTarget):9 with $macFormatted"