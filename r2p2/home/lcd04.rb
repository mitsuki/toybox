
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
@font["0"] = ff.seg7(1,1,1,0,1,1,1); print "0"
@font["1"] = ff.seg7(0,0,1,0,0,1,0); print "1"
@font["2"] = ff.seg7(1,0,1,1,1,0,1); print "2"
@font["3"] = ff.seg7(1,0,1,1,0,1,1); print "3"
@font["4"] = ff.seg7(0,1,1,1,0,1,0); print "4"
@font["5"] = ff.seg7(1,1,0,1,0,1,1); print "5"
@font["6"] = ff.seg7(1,1,0,1,1,1,1); print "6"
@font["7"] = ff.seg7(1,1,1,0,0,1,0); print "7"
@font["8"] = ff.seg7(1,1,1,1,1,1,1); print "8"
@font["9"] = ff.seg7(1,1,1,1,0,1,1); print "9"
@font[":"] = ff.colon(5);            print ":"
@font["."] = ff.period(5);           print "."
ff = nil
puts " done."

@lcd = PicoLCD114.new.start.clear(Framebuf::BLACK).show

def draw_text(x, y, sp, t)
    t.each_char do |c|
        f = @font[c]
        @lcd.bitblt(x, y, f.width, f.height, f)
        x += f.width + sp
    end
end

vs = 12
hs = 4

day = nil
loop do
    t = Time.now
    if t.mday != day
        draw_text(0, vs, hs,
            sprintf("%04d.%02d.%02d", t.year, t.mon, t.mday))
        day = t.mday
    end
    draw_text((fw + hs) * 2, PicoLCD114::HEIGHT - fh - vs, hs,
        sprintf("%02d:%02d:%02d", t.hour, t.min, t.sec))
    while t.sec == Time.now.sec
    end
end


