# Create Simulator
set ns [new Simulator]

# Create Trace File
set tf [open out.tr w]
$ns trace-all $tf

# Create NAM File
set nf [open out.nam w]
$ns namtrace-all $nf

# Define Finish Procedure
proc finish {} {
    global ns tf nf
    $ns flush-trace
    close $tf
    close $nf
    exec nam out.nam &
    exit 0
}

# Create 6 Nodes
set n0 [$ns node]
set n1 [$ns node]
set n2 [$ns node]
set n3 [$ns node]
set n4 [$ns node]
set n5 [$ns node]

# Create Star Topology
# n0 acts as the central node

$ns duplex-link $n0 $n1 1Mb 10ms DropTail
$ns duplex-link $n0 $n2 1Mb 10ms DropTail
$ns duplex-link $n0 $n3 1Mb 10ms DropTail
$ns duplex-link $n0 $n4 1Mb 10ms DropTail
$ns duplex-link $n0 $n5 1Mb 10ms DropTail

# Set Queue Limits
$ns queue-limit $n0 $n1 10
$ns queue-limit $n0 $n2 10
$ns queue-limit $n0 $n3 10
$ns queue-limit $n0 $n4 10
$ns queue-limit $n0 $n5 10

# Set Node Positions
$ns duplex-link-op $n0 $n1 orient right
$ns duplex-link-op $n0 $n2 orient right-down
$ns duplex-link-op $n0 $n3 orient down
$ns duplex-link-op $n0 $n4 orient left-down
$ns duplex-link-op $n0 $n5 orient left

# Create UDP Agents
set udp0 [new Agent/UDP]
$ns attach-agent $n1 $udp0

set udp1 [new Agent/UDP]
$ns attach-agent $n2 $udp1

# Create Null Agents
set null0 [new Agent/Null]
$ns attach-agent $n4 $null0

set null1 [new Agent/Null]
$ns attach-agent $n5 $null1

# Connect Agents
$ns connect $udp0 $null0
$ns connect $udp1 $null1

# Create CBR Traffic
set cbr0 [new Application/Traffic/CBR]
$cbr0 set packetSize_ 512
$cbr0 set interval_ 0.01
$cbr0 attach-agent $udp0

set cbr1 [new Application/Traffic/CBR]
$cbr1 set packetSize_ 512
$cbr1 set interval_ 0.01
$cbr1 attach-agent $udp1

# Start Traffic
$ns at 0.5 "$cbr0 start"
$ns at 1.0 "$cbr1 start"

# Stop Traffic
$ns at 4.0 "$cbr0 stop"
$ns at 4.5 "$cbr1 stop"

# Finish Simulation
$ns at 5.0 "finish"

# Run Simulation
$ns run
