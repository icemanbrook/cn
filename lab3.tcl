# Ethernet LAN with two FTP/TCP flows. The default is five hosts.
set hostCount 5
if {$argc > 1} {
    puts stderr "Usage: ns lab3.tcl ?host-count?"
    exit 1
}
if {$argc == 1} {
    set hostCount [lindex $argv 0]
    if {![string is integer -strict $hostCount] || $hostCount < 5} {
        puts stderr "The LAN needs at least five hosts."
        exit 1
    }
}

set ns [new Simulator]
set traceFile [open lab3.tr w]
set namFile [open lab3.nam w]
$ns trace-all $traceFile
$ns namtrace-all $namFile

set hosts {}
for {set i 0} {$i < $hostCount} {incr i} {
    lappend hosts [$ns node]
}
$ns make-lan $hosts 10Mb 10ms LL Queue/DropTail Mac/802_3 Channel

set tcp1 [new Agent/TCP]
set sink1 [new Agent/TCPSink]
$tcp1 set fid_ 1
$ns attach-agent [lindex $hosts 0] $tcp1
$ns attach-agent [lindex $hosts 3] $sink1
$ns connect $tcp1 $sink1
set ftp1 [new Application/FTP]
$ftp1 attach-agent $tcp1

set tcp2 [new Agent/TCP]
set sink2 [new Agent/TCPSink]
$tcp2 set fid_ 2
$ns attach-agent [lindex $hosts 1] $tcp2
$ns attach-agent [lindex $hosts 4] $sink2
$ns connect $tcp2 $sink2
set ftp2 [new Application/FTP]
$ftp2 attach-agent $tcp2

proc finish {} {
    global ns traceFile namFile
    $ns flush-trace
    close $traceFile
    close $namFile
    exit 0
}

$ns at 0.5 [list $ftp1 start]
$ns at 1.0 [list $ftp2 start]
$ns at 4.0 [list $ftp1 stop]
$ns at 4.5 [list $ftp2 stop]
$ns at 5.0 finish
$ns run
