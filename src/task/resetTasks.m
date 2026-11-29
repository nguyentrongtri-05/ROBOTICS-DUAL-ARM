function resetTasks(app)
% RESETTASKS  Huy moi task con (PSTART) va giai phong cac truc.
%   Goi khi dat lai con tro / nap job moi / reset phong thi nghiem.
    app.S.tasks = {};
    app.S.axisOwner = [-1 -1 -1];
    app.S.subLine = '-';     % ep updateTaskLabel ve lai (an dong SUB)
    updateTaskLabel(app);
end
