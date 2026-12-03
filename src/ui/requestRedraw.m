function requestRedraw(app)
% REQUESTREDRAW  Ve lai sau 1 lenh (DOUT, SET/INC..., ket thuc MOV).
%   Dang chay job (vong runProgram), task nen (runSubTasks) hay cellTick: KHONG ve ngay -
%   renderAndPace / cellTick se ve theo nhip khung hinh. Moi lan updateAll ton hang chuc ms,
%   ve sau tung lenh lam mo phong cham hon thoi gian thuc nhieu lan.
    if app.S.running || app.S.inCell || app.S.inSubTick
        return;
    end
    updateAll(app);
end
