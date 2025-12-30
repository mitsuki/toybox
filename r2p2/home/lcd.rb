
require 'PicoLCD114'

m = Machine.new
lcd = PicoLCD114.new
[   "\xFF\xFF", 
    "\x00\x01",
    "\x00\x02",
    "\x00\x04",
    "\x00\x08",
    "\x00\x10",
    "\x00\x20",
    "\x00\x40",
    "\x00\x80",
    "\x01\x00",
    "\x02\x00",
    "\x04\x00",
    "\x08\x00",
    "\x10\x00",
    "\x20\x00",
    "\x40\x00",
    "\x80\x00",
    "\x00\x00"].
each do |v|
    lcd.show(v * PicoLCD114::WIDTH, PicoLCD114::HEIGHT)
    m.busy_wait_ms(100)
end
puts("done.")
