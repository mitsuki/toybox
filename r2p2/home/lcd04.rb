
if ARGV.size == 0
    raise "Usage: ./lcd04.rb Y M D h m s"
end
Machine.set_hwclock Time.local(ARGV[0], ARGV[1], ARGV[2], ARGV[3], ARGV[4], ARGV[5]).to_i

require 'PicoLCD114'
require 'fontfactory'

print "Creating fonts "
fw = 24
fh = 48
ff = FontFactory.new(fw, fh, 4, Framebuf::WHITE)
@font = {}
10.times do |i| @font[i.to_s] = ff.seg7_num(i) ; print i ; end
@font[":"] = ff.colon(5);   print ":"
@font["."] = ff.period(5);  print "."
ff = nil
puts " done."

@lcd = Display.new.start.clear(Framebuf::BLACK).show

def draw_text(x, y, sp, t)
    t.each_char do |c|
        f = @font[c]
        @lcd.bitblt(x, y, f.width, f.height, f)
        x += f.width + sp
    end
end

hs = 4
day = nil
loop do
    t = Time.now
    if t.mday != day
        draw_text(0, 10, hs, sprintf("%04d.%02d.%02d", t.year, t.mon, t.mday))
        day = t.mday
    end
    draw_text((fw + hs) * 2, 80, hs, sprintf("%02d:%02d:%02d", t.hour, t.min, t.sec))
    while t.sec == Time.now.sec
    end
end


