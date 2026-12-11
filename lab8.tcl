# Program 8: sliding-window (Selective Repeat)
# NS-2 scheduler model: DATA and ACK each take 10 ms.
# Frame 2 is deliberately lost on its first transmission.
set ns [new Simulator]
set window 3
set total 6
set delay 0.01
set timeout 0.05
set base 0
set next 0
set expected 0
set transmissions 0

proc fillWindow {} {
    global base next window total
    while {$next < $total && $next < $base + $window} {
        sendFrame $next
        incr next
    }
}

proc sendFrame {seq} {
    global ns delay transmissions attempts timeout
    incr transmissions
    set attempt [incr attempts($seq)]
    puts "SEND $seq (attempt $attempt)"
    if {$seq == 2 && $attempt == 1} {
        puts "LOST $seq"
    } else {
        $ns at [expr {[$ns now] + $delay}] [list receiveFrame $seq]
    }
    $ns at [expr {[$ns now] + $timeout}] [list timedOut $seq $attempt]
}

proc receiveFrame {seq} {
    global ns delay expected received
    if {![info exists received($seq)]} {
        set received($seq) 1
        puts "RECEIVE $seq (buffer if out of order)"
        while {[info exists received($expected)]} {
            puts "DELIVER $expected"
            incr expected
        }
    }
    $ns at [expr {[$ns now] + $delay}] [list receiveAck $seq]
}

proc receiveAck {seq} {
    global ns base total transmissions acked
    puts "ACK frame $seq"
    set acked($seq) 1
    while {[info exists acked($base)]} {
        incr base
    }
    if {$base == $total} {
        puts [format "Delivered %d frames in %.0f ms, %d transmissions" \
            $total [expr {1000 * [$ns now]}] $transmissions]
        exit 0
    }
    fillWindow
}

proc timedOut {seq attempt} {
    global acked attempts
    if {![info exists acked($seq)] && $attempt == $attempts($seq)} {
        puts "TIMEOUT: resend only frame $seq"
        sendFrame $seq
    }
}

$ns at 0.0 fillWindow
$ns run
