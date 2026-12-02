function ok = ioWired(kind, n, cab)
% IOWIRED  Tin hieu OT#n / IN#n co noi vao tu dieu khien cab khong.
%   So I/O trong cell danh khong trung nhau giua 2 tu (tu 1: R1, bang tai + chan tram 1 + cap phoi,
%   tram xep 1, dau vao 1 May PT; tu 2: R2, tram 2, tram xep 2, dau vao 2 May PT). Moi tu deu co rieng:
%   OT#7 (den/coi), OT#9 / OT#10 (lien dong sang tu kia), IN#7 (cua an toan), IN#8 (dau vao May PT
%   CUA TU san sang doi khay), IN#9 (ma vach OK cua mau o tram gap CUA TU), IN#10 / IN#11 (lien dong
%   tu tu kia), IN#12 (het lo). IN#5 (phoi o tram 2) noi ca 2 tu: TU 1 doc de chia phoi (can tai).
%   kind = 'OT' | 'IN'.
    if strcmpi(kind, 'OT')
        own = [1 2 1 1 1 1 0 2 0 0];
    else
        own = [1 1 2 1 0 2 0 0 0 0 0 0];
    end
    ok = n >= 1 && n <= numel(own) && (own(n) == 0 || own(n) == cab);
end
