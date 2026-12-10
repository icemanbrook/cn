# Ping across a six-node ring while UDP traffic loads the same path.
# Run with 256Kb as the optional link rate to exercise congestion.
set bottleneck 1Mb
if {$argc > 1} {
    puts stderr "Usage: ns lab2.tcl ?bottleneck-rate?"
    exit 1
}
if {$argc == 1} {
    set bottleneck [lindex $argv 0]
    if {![regexp {^[1-9][0-9]*(Kb|Mb)$} $bottleneck]} {
        puts stderr "Use a positive rate such as 256Kb or 1Mb."
        exit 1
    }
}

set ns [new Simulator]
set traceFile [open lab2.tr w]
set namFile [open lab2.nam w]
$ns trace-all $traceFile
$ns namtrace-all $namFile

for {set i 0} {$i < 6} {incr i} {
    set node($i) [$ns node]
}

# The notes list the queue limits but leave out the links.
foreach {from to rate} [list 0 1 $bottleneck 1 2 1Mb 2 3 1Mb \
                             3 4 1Mb 4 5 1Mb 5 0 1Mb] {
    $ns duplex-link $node($from) $node($to) $rate 10ms DropTail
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

Agent/Ping instproc recv {from rtt} {
    $self instvar node_
    puts "Node [$node_ id] received a ping reply from node $from (RTT $rtt ms)"
}

set ping0 [new Agent/Ping]
set ping3 [new Agent/Ping]
$ns attach-agent $node(0) $ping0
$ns attach-agent $node(3) $ping3
$ns connect $ping0 $ping3

proc finish {} {
    global ns traceFile namFile
    $ns flush-trace
    close $traceFile
    close $namFile

    set trace [open lab2.tr r]
    set drops 0
    while {[gets $trace line] >= 0} {
        if {[regexp {^d[ \t]} $line]} {
            incr drops
        }
    }
    close $trace
    puts "Packets dropped: $drops"
    exit 0
}

$ns at 0.25 [list $ping0 send]
$ns at 0.5 [list $cbr start]
$ns at 2.0 [list $ping0 send]
$ns at 4.5 [list $cbr stop]
$ns at 4.75 [list $ping0 send]
$ns at 5.0 finish
$ns run
