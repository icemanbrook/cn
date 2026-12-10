# Three-node point-to-point network with duplex links.
set ns [new Simulator]
set traceFile [open out.tr w]
set namFile [open out.nam w]
$ns trace-all $traceFile
$ns namtrace-all $namFile

set n0 [$ns node]
set n1 [$ns node]
set n2 [$ns node]

$ns duplex-link $n0 $n1 1Mb 10ms DropTail
$ns duplex-link $n1 $n2 1Mb 10ms DropTail
$ns queue-limit $n0 $n1 5
$ns queue-limit $n1 $n2 5

set tcp [new Agent/TCP]
set sink [new Agent/TCPSink]
$ns attach-agent $n0 $tcp
$ns attach-agent $n2 $sink
$ns connect $tcp $sink

set cbr [new Application/Traffic/CBR]
$cbr attach-agent $tcp

proc finish {} {
    global ns traceFile namFile
    $ns flush-trace
    close $traceFile
    close $namFile

    set trace [open out.tr r]
    set drops 0
    while {[gets $trace line] >= 0} {
        if {[regexp {^d[ \t]} $line]} {
            incr drops
        }
    }
    close $trace
    puts "Packets dropped: $drops"
    catch {exec nam out.nam &}
    exit 0
}

$ns at 0.1 [list $cbr start]
$ns at 1.0 [list $cbr stop]
$ns at 1.5 finish
$ns run
