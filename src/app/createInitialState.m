function S = createInitialState(baseDir, jbiFile)
    % Gioi han khop theo motomini_macro.xacro (deg)
    S.jointLimitsDeg = [
        -170.0,  170.0;   % J1 (S)
         -85.0,   90.0;   % J2 (L)
         -50.0,   90.0;   % J3 (U)
        -140.0,  140.0;   % J4 (R)
         -30.0,  210.0;   % J5 (B)
        -360.0,  360.0    % J6 (T)
    ];
    S.jointNames = {'S (J1)', 'L (J2)', 'U (J3)', 'R (J4)', 'B (J5)', 'T (J6)'};
    S.jointMaxSpd = [315 315 420 600 600 600];   % deg/s - MotoMINI
    S.linJointSpdLimit = 1.0;   % MOVL/MOVC: alarm AL3003 khi 1 khop can > (he so x toc do toi da) - di qua diem ky di

    % Vi tri robot (v9): 2 robot doi dien 2 ben bang tai (x = 0.22). Moi robot quay LUNG ve bang tai
    % (S = 0 huong ra ngoai) nen vung chet +-10 deg cua truc S nam phia bang tai: robot di vong sau lung
    % giua cac tram cua minh, khong quet ngang vung gap cua robot kia.
    S.T_world_r1 = rotz_tform(pi);                     % R1 tai goc WORLD, truc X cua R1 = -X world
    S.T_world_r2 = trvec2tform_local([0.44, 0.0, 0.0]);
    S.userFrameDef = [-250 -20 0 30];             % X, Y, Z (mm), Rz (deg) - ban trong phia truoc R1 (v9)
    S.T_world_user1 = userFrameFromDef(S.userFrameDef);
    S.ufTeachPts = nan(3, 3);
    S.toolOffsetMM = [0 0 50];                    % TOOL#0: dau hut 50 mm duoi tool0
    S.homeDeg = [0, 15, 25, 0, -10, 0; 0, 15, 25, 0, -10, 0];

    S.qDeg = S.homeDeg;
    S.activeRobot = 1;
    S.coordMode = 'WORLD';
    S.servoOn = true;
    S.eStop = false;
    S.alarm = '';
    S.mode = 'TEACH';
    S.cycleMode = '1CYCLE';
    S.ovrPct = 50;
    S.spdLevel = 3;
    S.running = false;
    S.busy = false;
    S.holdReq = false;
    S.detachTo = 0;              % >0: doi pendant sang tu nay khi tu 1 dang chay chan (switchPendant -> runProgram)

    % I/O & thanh ghi
    S.out = false(1, 8);
    S.inForce = nan(1, 12);      % IN#1..IN#12 (NaN = tu dong theo cam bien; o 10/11 dung S.inForceX)
    S.xout = false(2, 2);        % OT#9/10 cua TU 1 (hang 1) / TU 2 (hang 2) -> IN#10/11 cua tu kia
    S.lamp = false(1, 2);        % OT#7 den/coi cua tung tu (S.out(7) = OR)
    S.inForceX = nan(2, 2);      % FORCE IN#10/11 cua tung tu
    S.doorClosed = true;
    S.analyzerReady = true;
    S.regI = zeros(1, 100);
    S.regB = zeros(1, 100);
    S.regR = zeros(1, 100);
    S.regCache = [];
    S.ioCache = [];
    S.posVarsP = containers.Map('KeyType', 'char', 'ValueType', 'any');
    S.varKeys = {};
    S.shiftOn = false;
    S.shiftVec = [0; 0; 0];
    S.runFrame = 'WORLD';

    % Hien thi
    S.showSafetyGlass = true;
    S.showFrames = true;
    S.showPath = true;
    S.showZone = true;
    S.pendantVisible = true;   % false = an Teach Pendant, khung 3D chiem toan man hinh
    S.kinPanelVisible = false; % bang DONG HOC (FK / IK / Jacobi / diem ky di) tren khung 3D (nut DONG HOC, phim F3)
    S.kinIK = struct('ok', [], 'q', [], 'T', [], 'rIdx', 0);   % ket qua GIAI IK gan nhat trong bang DONG HOC
    S.pendantHiddenZoom = 1.15; % he so phong to them khi an Pendant (ngoai phan tu dong do khung rong hon)
    S.trail = {zeros(0, 3), zeros(0, 3)};
    S.pathPts = zeros(0, 3);
    S.pathRob = zeros(0, 1);
    S.orbitOn = false;
    S.orbitP0 = [0 0];
    S.orbitV0 = [0 0];
    S.keyJog = false;
    S.jogHold = [];              % nut jog dang nhan giu (startJogHold / jogHoldTick / stopJogHold)
    S.jogHoldDelay = 0.35;       % giu nut lau hon (s) thi jog lien tuc

    % Phoi mau, bang tai, khay
    % Cac phoi mau dang co tren day chuyen (toi da S.maxSamples), moi phan tu:
    %   pos [x y z] (m), state conv | r1_grip | r2_grip | free | fallen,
    %   good (nhan ma vach doc duoc), scanned (da qua tram quet ma), no (so thu tu),
    %   grip (tam mau trong he TCP khi dang hut)
    % v9: 1 bang tai chung doc +Y tai x = S.convX. Cap phoi -> quet ma -> tram 1 (chan bat len OT#4, R1)
    %   -> tram 2 (cuoi bang tai, R2). Chan tram 1 ha xuong thi phoi chay toi R2: robot nao ranh thi lay.
    S.convX = 0.22;              % duong tam bang tai (m)
    S.convY = [-0.48, 0.16];     % 2 dau bang tai (m)
    S.convFeedY = -0.45;         % vi tri cap phoi (OT#5 TU 1)
    S.scanY = -0.33;             % cong quet ma vach
    S.stop1Y = -0.12;            % tram 1: chan bat len (OT#4) + cam bien IN#1 - R1 gap
    S.stop2Y = 0.12;             % tram 2: chan cuoi bang tai + cam bien IN#5 - R2 gap
    S.convSpeed = 0.30;          % toc do bang tai (m/s)
    S.convGap = 0.040;           % khoang cach toi thieu giua 2 phoi tren bang tai (m)
    S.maxSamples = 10;
    S.smp = newSample([S.convX, S.convFeedY, 0.021], 0, true);
    S.smp = S.smp([]);           % bang tai trong - bo cap phoi (OT#5) cap theo lo
    % So luong san xuat (sua bang applyProdParams; job doc qua bien I010/I011/R010/R011):
    %   lotSize = so phoi cap moi lo (IN#12 "het lo" khi cap du va bang tai trong),
    %   feedPeriod = nhip cap phoi tu dong khi OT#5 giu ON (s), ngEvery = phoi thu n, 2n... loi nhan,
    %   trayRows x trayCols o moi khay, pitchX / pitchY = buoc o (mm) theo X / Y cua khay.
    S.prod = struct('lotSize', 30, 'feedPeriod', 0.9, 'ngEvery', 5, ...
        'trayRows', 2, 'trayCols', 3, 'pitchX', 45, 'pitchY', 50);
    S.lotFed = 0;                % so phoi da cap trong lo hien tai
    S.feedT = 0;                 % thoi gian tu lan cap phoi gan nhat (bo cap tu dong)
    S.racks = newRacks();        % 4 khay: A1/A2 phia R1, B1/B2 phia R2 - xem newRacks / rackGeom
    S.an = newAnalyzer();        % 2 dau vao May PT (doc lap) - xem newAnalyzer
    S.places = {};
    S.sampleNo = 0;              % so thu tu phoi mau da cap
    S.nextNG = false;            % nut "MAU KE TIEP: LOI NHAN" (tab I/O)
    S.scan = struct('done', false, 'ok', false);   % ket qua quet gan nhat (IN#9 khi tram gap trong)
    S.binCount = 0;              % tong so mau trong 2 thung loai
    S.binN = [0 0];              % so mau trong thung loai 1 (phia R1) / 2 (phia R2)
    S.lastWorldTic = tic;

    % An toan
    S.zoneEnable = true;
    S.zoneCenter = [0.22, 0.00, 0.08];   % vung giao thoa tren bang tai giua 2 tram gap (moi robot chi gap o tram cua minh)
    S.zoneSize = [0.10, 0.12, 0.16];
    S.collEnable = true;
    S.collClear = 0.005;         % khe ho toi thieu R1-R2 (m)
    S.envCollEnable = true;      % va cham robot - vat the trong phong
    S.envTol = 0.0015;           % dung sai ngam (m)
    S.obstacles = getLabObstacles();
    S.hitVisible = false;

    % Dong ho mo phong & ghi du lieu
    S.simTime = 0;
    S.simDt = 0.02;              % buoc mo phong co dinh 20 ms
    S.rtFactor = 1;              % 1x, 2x, 5x, Inf (toi da)
    S.paceTic = tic;
    S.paceSim0 = 0;
    S.lastRenderWall = -inf;
    S.recOn = true;
    S.rec.nCols = numel(getRecColumns());
    S.rec.data = nan(10000, S.rec.nCols);
    S.rec.n = 0;
    S.lastRun = [];

    % Phong thi nghiem: bai tap, cham diem, loi gia lap
    S.lab = struct('id', 0, 'startSim', 0, 'startTime', datetime('now'), 'alarms', 0, ...
        'blocked', 0, 'targetT', eye(4), 'result', {{}}, 'fwdSteps', 0, 'prevLot', []);
    S.lab3Lot = 8;               % co lo cua Bai 3 (phoi le R1, phoi chan R2; phoi 5 loi nhan -> 7 mau tot)
    S.lab3Baseline = 32.9;       % chu ky cap job tuan tu LAB_WORKCELL_SEQ + LAB_SEQ_R2, lo S.lab3Lot (OVR 100%, dong ho mo phong, v9)
    S.lab3Target = 18.0;         % muc tieu bai 3 (can cho R1 / R2 lam song song; cap job AUTO cung lo dat ~10.0 s)
    S.fault.in1Stuck = false;

    % Job
    S.jobLines = getDefaultInformProgram();
    S.jobDir = baseDir;
    S.jobFile = jbiFile;
    S.jobName = 'LAB_WORKCELL_AUTO';
    S.prog = compileJob({});
    S.cursor = 1;
    S.ctx = [];
    S.stack = {};
    S.pendingCall = [];
    % Da nhiem PSTART / PWAIT (task con chay song song voi job chinh)
    S.tasks = {};               % cell cac task con (xem startSubTask)
    S.curTask = 0;              % task dang thuc thi: 0 = job chinh, n = SUBn
    S.noBlock = false;          % true khi dang chay task con: lenh can thoi gian tra ve 'op'
    S.pendingOp = [];           % lenh cho vua tao (task con)
    S.opNextPc = 1;
    S.axisOwner = [-1 -1 -1];   % task dang dieu khien R1, R2 (o 3 du phong) (-1 = tu do)
    S.inSubTick = false;
    S.inCell = false;            % dang buoc cell (cellTick / api.runCell): bo dinh thoi the gioi khong buoc chong len
    S.subAccum = 0;             % thoi gian lenh khong chuyen dong cua job chinh chua chia cho task con
    S.subLine = '';
    S.undo = {};
    S.textMode = false;
    S.lineEditAuto = '';
    S.cycleCount = 0;
    S.cycleSimStart = [];
    S.lastCycleTime = 0;
    S.log = {};
    S.vjTeach = 50;
    S.vTeach = 150;
    % Hai tu dieu khien (moi robot 1 YRC1000micro + Teach Pendant rieng, xem src/cab):
    %   app.S chua trang thai cua tu DANG HIEN tren pendant (viewCab); tu kia nam trong
    %   cabStore{k} (cac truong cabFields: job, che do, OVR, bien I/B/R/P...).
    S.viewCab = 1;              % pendant dang cam: 1 = TU 1 (R1), 2 = TU 2 (R2)
    S.curCab = 1;               % tu dang thuc thi lenh (I/O, bien, robot duoc phep)
    S.cellAccum = 0;            % thoi gian mo phong con no khi chi tu kia chay nen (cellTick)
    S.cabStore = {[], initCabStore(S, getBuiltinJob('LAB_R2_AUTO'), 'LAB_R2_AUTO', ...
        fullfile(baseDir, 'LAB_R2_AUTO.JBI'), 2)};
end
