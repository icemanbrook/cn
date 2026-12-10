# Five-node Ethernet LAN with two FTP/TCP flows.
set ns [new Simulator]
set traceFile [open out.tr w]
set namFile [open out.nam w]
$ns trace-all $traceFile
$ns namtrace-all $namFile

set n0 [$ns node]
set n1 [$ns node]
set n2 [$ns node]
set n3 [$ns node]
set n4 [$ns node]
$ns make-lan [list $n0 $n1 $n2 $n3 $n4] 10Mb 10ms LL Queue/DropTail Mac/802_3 Channel

set tcp1 [new Agent/TCP]
set sink1 [new Agent/TCPSink]
$ns attach-agent $n0 $tcp1
$ns attach-agent $n3 $sink1
$ns connect $tcp1 $sink1
set ftp1 [new Application/FTP]
$ftp1 attach-agent $tcp1

set tcp2 [new Agent/TCP]
set sink2 [new Agent/TCPSink]
$ns attach-agent $n1 $tcp2
$ns attach-agent $n4 $sink2
$ns connect $tcp2 $sink2
set ftp2 [new Application/FTP]
$ftp2 attach-agent $tcp2

proc finish {} {
    global ns traceFile namFile
    $ns flush-trace
    close $traceFile
    close $namFile
    catch {exec nam out.nam &}
    exit 0
}

$ns at 0.5 [list $ftp1 start]
$ns at 1.0 [list $ftp2 start]
$ns at 4.0 [list $ftp1 stop]
$ns at 4.5 [list $ftp2 stop]
$ns at 5.0 finish
$ns run
