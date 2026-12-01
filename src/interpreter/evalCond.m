function [val, valid] = evalCond(app, c)
    val = false;
    valid = true;
    c = strtrim(upper(c));
    tok = regexp(c, '^(IN|OT)#\((\d+)\)\s*=\s*(ON|OFF)$', 'tokens', 'once');
    if ~isempty(tok)
        n = str2double(tok{2});
        if ~ioWired(tok{1}, n, app.S.curCab)
            % I/O khong noi vao tu dang chay -> bao loi (dieu kien coi nhu sai)
            if isempty(app.S.alarm)
                raiseAlarm(app, 2007, sprintf('%s#(%d) khong noi voi TU %d - dung tin hieu lien dong IN#10/11, OT#9/10', ...
                    tok{1}, n, app.S.curCab));
            end
            return;
        end
        if strcmp(tok{1}, 'IN')
            cur = getInput(app, n);
        else
            cur = getOutput(app, n);
        end
        val = (cur == strcmp(tok{3}, 'ON'));
        return;
    end
    tok = regexp(c, '^([IBR]\d+)\s*(<>|!=|==|<=|>=|=|<|>)\s*(\S+)$', 'tokens', 'once');
    if ~isempty(tok)
        a = getVar(app, tok{1});
        b = getOperand(app, tok{3});
        if isnan(a) || isnan(b)
            valid = false;
            return;
        end
        switch tok{2}
            case {'=', '=='},  val = (a == b);
            case {'<>', '!='}, val = (a ~= b);
            case '<',  val = (a < b);
            case '<=', val = (a <= b);
            case '>',  val = (a > b);
            case '>=', val = (a >= b);
        end
        return;
    end
    valid = false;
end
