function setIfChanged(h, prop, val)
    cur = get(h, prop);
    if isa(cur, 'matlab.lang.OnOffSwitchState')
        cur = char(cur);
    end
    if ~isequal(cur, val)
        set(h, prop, val);
    end
end
