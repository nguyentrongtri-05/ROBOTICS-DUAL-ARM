function out = onOff(flag, a, b)
    if nargin < 2
        a = 'ON';
        b = 'OFF';
    end
    if flag
        out = a;
    else
        out = b;
    end
end
