# Six-node network with UDP/CBR traffic.
set ns [new Simulator]
set traceFile [open out.tr w]
set namFile [open out.nam w]
$ns trace-all $traceFile
$ns namtrace-all $namFile

for {set i 0} {$i < 6} {incr i} {
    set node($i) [$ns node]
}

# The notes list the queue limits but leave out the links.
foreach {from to} {0 1 1 2 2 3 3 4 4 5 5 0} {
    $ns duplex-link $node($from) $node($to) 1Mb 10ms DropTail
    $ns queue-limit $node($from) $node($to) 5
}

set udp [new Agent/UDP]
set sink [new Agent/Null]
$ns attach-agent $node(0) $udp
$ns attach-agent $node(3) $sink
$ns connect $udp $sink

set cbr [new Application/Traffic/CBR]
$cbr set packetSize_ 512
$cbr set interval_ 0.01
$cbr attach-agent $udp

proc finish {} {
    global ns traceFile namFile
    $ns flush-trace
    close $traceFile
    close $namFile
    exit 0
}

$ns at 0.5 [list $cbr start]
$ns at 4.5 [list $cbr stop]
$ns at 5.0 finish
$ns run
