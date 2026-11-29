function v = getOperand(app, s)
    if ~isempty(regexp(s, '^[IBR]\d+$', 'once'))
        v = getVar(app, s);
    else
        v = str2double(s);
    end
end
