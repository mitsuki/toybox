
class Integer
    def L
        self & 0xFF
    end
    def H
        (self >> 8) & 0xFF
    end
    def WORD
        self & 0xFFFF
    end
    def DWORD
        self & 0xFFFFFFFF
    end
end

class String
    def L
        self[0].ord
    end
    def H
        self[1].ord
    end
    def WORD
        self[0].ord + (self[1].ord << 8)
    end
    def DWORD
        self[0].ord + (self[1].ord << 8) + (self[2].ord << 16) + (self[3].ord << 24)
    end
end
