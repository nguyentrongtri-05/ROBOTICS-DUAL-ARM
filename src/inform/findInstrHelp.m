function [k, H] = findInstrHelp(u)
% FINDINSTRHELP  Tim muc tra cuu (getInstructionHelp) ung voi 1 dong lenh.
%   [k, H] = findInstrHelp(u): k = chi so trong H, 0 neu khong nhan ra lenh.
    H = getInstructionHelp();
    u = strtrim(upper(u));
    k = 0;
    if isempty(u), return; end
    for i = 1:numel(H)
        if ~isempty(regexp(u, H(i).match, 'once'))
            k = i;
            return;
        end
    end
end
