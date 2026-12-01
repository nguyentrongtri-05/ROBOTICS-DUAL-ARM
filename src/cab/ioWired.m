function ok = ioWired(kind, n, cab)
% IOWIRED  Tin hieu OT#n / IN#n co noi vao tu dieu khien cab khong.
%   So I/O trong cell danh khong trung nhau giua 2 tu (tu 1: R1, BT1 + cap phoi BT1, khay A;
%   tu 2: R2, BT2 + cap phoi BT2, khay B, may PT). Moi tu deu co rieng: OT#7 (den/coi), OT#9 / OT#10
%   (lien dong sang tu kia), IN#7 (cua an toan), IN#9 (ma vach OK cua mau o chan cuoi bang tai CUA TU),
%   IN#10 / IN#11 (lien dong tu tu kia).
%   kind = 'OT' | 'IN'.
    if strcmpi(kind, 'OT')
        own = [1 2 1 2 1 2 0 2 0 0];
    else
        own = [1 1 2 1 2 2 0 2 0 0 0];
    end
    ok = n >= 1 && n <= numel(own) && (own(n) == 0 || own(n) == cab);
end
