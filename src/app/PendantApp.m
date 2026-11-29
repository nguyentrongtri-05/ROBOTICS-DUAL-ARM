classdef PendantApp < handle
% PENDANTAPP  Bo chua trang thai dung chung cua toan bo ung dung Teach Pendant.
%
%   Moi ham trong thu muc src/ nhan doi tuong nay lam tham so dau tien (app)
%   va doc/ghi trang thai qua app.S, app.UI, app.G, ...
%   Vi PendantApp la lop handle nen moi thay doi (vd: app.S.running = true)
%   co hieu luc ngay cho tat ca cac ham khac - giong cach cac nested function
%   dung chung bien trong ban 1 file truoc day.
%
%   Xem them: motomini_teach_pendant, createInitialState, buildUI, build3DLabScene

    properties
        S = struct()        % Trang thai he thong: robot, job, I/O, bien, alarm... (createInitialState)
        UI = struct()       % Handle cac dieu khien giao dien Teach Pendant (buildUI)
        G = struct()        % Handle cac doi tuong do hoa 3D: robot, phoi, duong day diem... (build3DLabScene)
        fig = []            % Figure chinh
        ax = []             % Truc 3D cua phong thi nghiem
        worldTimer = []     % Timer mo phong bang tai khi robot dung yen (onWorldTick)
        baseDir = ''        % Thu muc goc btl/
        meshDir = ''        % Thu muc mesh STL cua MotoMINI
        jbiFileDefault = '' % File job INFORM mac dinh (LAB_WORKCELL_AUTO.JBI)
    end
end
