function str = setNumParam(str, keyName, val)
    pat = ['\<', keyName, '\s*=\s*[-+]?[\d\.]+'];
    rep = sprintf('%s=%.2f', keyName, val);
    if isempty(regexp(str, pat, 'once', 'ignorecase'))
        str = [str, ' ', rep];
    else
        str = regexprep(str, pat, rep, 'once', 'ignorecase');
    end
end
