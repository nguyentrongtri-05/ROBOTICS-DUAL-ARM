function tf = isNoopLine(lin)
    u = strtrim(lin);
    tf = isempty(u) || startsWith(u, '''') || startsWith(u, '//');
end
