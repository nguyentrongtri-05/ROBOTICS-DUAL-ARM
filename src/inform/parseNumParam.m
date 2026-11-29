function val = parseNumParam(str, keyName, defaultVal)
    pat = ['\<', keyName, '\s*=\s*([-+]?[\d\.]+)'];
    tok = regexp(str, pat, 'tokens', 'once', 'ignorecase');
    val = defaultVal;
    if ~isempty(tok)
        v = str2double(tok{1});
        if ~isnan(v), val = v; end
    end
end
