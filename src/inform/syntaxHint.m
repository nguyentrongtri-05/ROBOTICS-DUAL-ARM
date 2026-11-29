function hint = syntaxHint(u)
% SYNTAXHINT  Goi y cach viet dung cho 1 dong lenh sai cu phap.
    u = strtrim(upper(u));
    [k, H] = findInstrHelp(u);
    if k > 0
        hint = ['dang dung: ', H(k).syntax];
    else
        kw = regexp(u, '^\S+', 'match', 'once');
        hint = sprintf('"%s" khong phai lenh INFORM duoc ho tro (bam ? de xem danh sach lenh)', kw);
    end
end
