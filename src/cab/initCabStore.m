function C = initCabStore(S, lines, jobName, jobFile, rob)
% INITCABSTORE  Trang thai ban dau cua mot tu dieu khien (dung trong createInitialState).
%   C co dung cac truong cabFields(); robot cua tu = rob, che do TEACH, bien = 0.
    C = struct();
    F = cabFields();
    for k = 1:numel(F)
        C.(F{k}) = S.(F{k});
    end
    C.jobLines = cellstr(lines);
    C.jobLines = C.jobLines(:);
    C.jobFile = jobFile;
    C.jobName = jobName;
    C.prog = compileJob(C.jobLines);
    C.cursor = 1;
    C.ctx = [];
    C.stack = {};
    C.pendingCall = [];
    C.mode = 'TEACH';
    C.cycleMode = '1CYCLE';
    C.activeRobot = rob;
    C.coordMode = 'WORLD';
    C.runFrame = 'WORLD';
    C.shiftOn = false;
    C.shiftVec = [0; 0; 0];
    C.regI = zeros(1, 100);
    C.regB = zeros(1, 100);
    C.regR = zeros(1, 100);
    C.posVarsP = containers.Map('KeyType', 'char', 'ValueType', 'any');   % map rieng (handle)
    kP = keys(C.prog.posP);
    for k = 1:numel(kP)
        C.posVarsP(kP{k}) = C.prog.posP(kP{k});
    end
    C.varKeys = {};
    C.regCache = [];
    C.undo = {};
    C.lineEditAuto = '';
    C.cycleCount = 0;
    C.cycleSimStart = [];
    C.lastCycleTime = 0;
    C.lastRun = [];
    C.holdReq = false;
    C.pathPts = zeros(0, 3);
    C.pathRob = zeros(0, 1);
end
