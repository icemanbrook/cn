# Program 7: stop-and-wait
# NS-2 scheduler model: DATA and ACK each take 10 ms.
# Frame 2 is deliberately lost on its first transmission.
set ns [new Simulator]
set window 1
set total 6
set delay 0.01
set timeout 0.05
set base 0
set next 0
set expected 0
set transmissions 0
set timerId 0

proc fillWindow {} {
    global base next window total
    while {$next < $total && $next < $base + $window} {
        sendFrame $next
        incr next
    }
}

proc sendFrame {seq} {
    global ns delay transmissions attempts
    incr transmissions
    set attempt [incr attempts($seq)]
    puts "SEND $seq (attempt $attempt)"
    if {$seq == 2 && $attempt == 1} {
        puts "LOST $seq"
    } else {
        $ns at [expr {[$ns now] + $delay}] [list receiveFrame $seq]
    }
}

proc receiveFrame {seq} {
    global ns delay expected
    if {$seq == $expected} {
        puts "DELIVER $seq"
        incr expected
    } else {
        puts "DISCARD $seq (expected $expected)"
    }
    $ns at [expr {[$ns now] + $delay}] [list receiveAck $expected]
}

proc receiveAck {ack} {
    global ns base total transmissions
    puts "ACK next expected $ack"
    if {$ack <= $base} {
        return
    }
    set base $ack
    if {$base == $total} {
        puts [format "Delivered %d frames in %.0f ms, %d transmissions" \
            $total [expr {1000 * [$ns now]}] $transmissions]
        exit 0
    }
    fillWindow
    startTimer
}

proc startTimer {} {
    global ns timeout timerId
    incr timerId
    $ns at [expr {[$ns now] + $timeout}] [list timedOut $timerId]
}

proc timedOut {id} {
    global timerId base next
    if {$id != $timerId} {
        return
    }
    puts "TIMEOUT: resend outstanding frames starting at $base"
    for {set seq $base} {$seq < $next} {incr seq} {
        sendFrame $seq
    }
    startTimer
}

$ns at 0.0 fillWindow
$ns at 0.0 startTimer
$ns run
