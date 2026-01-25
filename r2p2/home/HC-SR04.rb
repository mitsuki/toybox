
trig = GPIO::new(0, GPIO::OUT)
echo = GPIO::new(1, GPIO::IN)

loop do
    trig.write 0
    Machine.busy_wait_ms 10
    trig.write 1
    Machine.busy_wait_ms 1
    trig.write 0

    while echo.low? ; end
    t1 = Machine.uptime_us
    while echo.high? ; end
    t2 = Machine.uptime_us

    puts (((t2 - t1) * 340 * 1000) / (1000 * 1000)) / 2

    Machine.busy_wait_ms 1000
end


