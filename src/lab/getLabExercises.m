function ex = getLabExercises(lab3Target, lab3Baseline, lab3Lot)
% GETLABEXERCISES  Danh sach bai thi nghiem (thu tu = thu tu trong popup tab THI NGHIEM).
%   ex(k).key - ma bai co dinh, dung trong onLabStart / gradeExercise
%   ex(k).num - so bai hien thi (BAI 0..4)
    if nargin < 3, lab3Lot = 8; end
    ex = struct('title', {}, 'desc', {}, 'starter', {});
    ex(1).title = 'BAI 1 - Jog & he toa do USER#1';
    ex(1).desc = {
        'MUC TIEU: Dung cac he toa do JOINT / WORLD / USER#1 de dua TCP cua R1 toi diem dich (truc toa do mau vang "DICH" trong 3D).'
        'DIEM DICH (he USER#1): X = 40.0, Y = -60.0, Z = 90.0 mm; dau hut thang dung, xoay theo USER#1 (Rx = 180, Ry = 0, Rz = 0 trong USER#1).'
        'YEU CAU: Che do TEACH, chi dung jog (khong chay job). Chon COORD = USER#1 de doc toa do tren LCD, ha toc do INCH de tinh chinh.'
        'TIEU CHI DAT: sai so vi tri <= 2.0 mm; sai so huong <= 2.0 deg; khong phat sinh alarm. Nhan CHAM DIEM khi xong.'
    };
    ex(1).starter = {};
    ex(2).title = 'BAI 2 - Day diem gap - dat chinh xac';
    ex(2).desc = {
        'MUC TIEU: Lap trinh R1 gap mau o TRAM 1 tren bang tai va dat dung vao O 1 cua khay A1 o TRAM XEP 1 (sau lung R1).'
        'GOI Y (WORLD): chan tram 1 (OT#4 ON) giu mau tai X = 220, Y = -120 mm, dinh nap mau o Z = 49 mm. O 1 khay tram xep 1 tai X = -65, Y = -265 mm; dat mau khi TCP o Z = 30 mm (dinh nap khi mau nam trong o).'
        'HUT DUOC KHI: lech XY <= 6 mm, lech Z -4..+5 mm so voi dinh nap, dau hut nghieng <= 15 deg. Do lech luc hut se mang theo toi diem dat.'
        'CAC BUOC: (1) DOUT OT#(3) ON (bang tai), DOUT OT#(4) ON (chan tram 1), PULSE OT#(5) (cap 1 phoi), WAIT IN#(1)=ON T=..; (2) MOVJ diem tiep can, MOVL xuong diem gap, OT#(1) ON, WAIT IN#(2)=ON; (3) nang len, toi tren o 1 khay, MOVL xuong, OT#(1) OFF, nang len, ve Home, tat bang tai.'
        'CHAM: chay job o PLAY - 1 CYCLE toi END roi nhan CHAM DIEM.'
        'TIEU CHI: toi END khong alarm; mau nam trong o khay A1 (tram xep 1); sai so dat <= 5 mm; do cao tha <= 5 mm; job co WAIT IN#(1).'
    };
    ex(2).starter = {
        '/JOB'; '//NAME BAI2_GAP_DAT'; '//POS'
        ''' Goi y (WORLD): gap tai X=220 Y=-120 Z=49 | dat vao o 1 khay tram xep 1 tai X=-65 Y=-265 Z=30 (mm)'
        'C00000=0.00,15.00,25.00,0.00,-10.00,0.00'
        '//INST'; 'NOP'
        ''' TODO 1: chay bang tai OT#(3), bat chan tram 1 OT#(4), cap phoi PULSE OT#(5), WAIT IN#(1)=ON T=5.00'
        ''' TODO 2: day diem tiep can + diem gap (MOVJ / MOVL), OT#(1) ON, WAIT IN#(2)=ON T=1.00'
        ''' TODO 3: nang len, toi tren o 1 khay, MOVL xuong, OT#(1) OFF, nang len, ve Home, tat OT#(3) / OT#(4)'
        'SETROBOT 1'
        'MOVJ C00000 VJ=50.00'
        'END'};
    ex(3).title = 'BAI 3 - Toi uu thoi gian chu ky';
    ex(3).desc = {
        sprintf('MUC TIEU: Giam thoi gian chu ky cua cap job TUAN TU LAB_WORKCELL_SEQ (TU 1: bang tai, cap phoi, R1 gap o tram 1) + LAB_SEQ_R2 (TU 2: R2 gap o tram 2) cho 1 lo %d phoi, ma van dam bao chat luong.', lab3Lot)
        'DIEU KIEN: PLAY - 1 CYCLE, OVR = 100%. Thoi gian tinh bang DONG HO MO PHONG (buoc 20 ms) nen khong phu thuoc toc do may tinh.'
        'GOI Y: tang VJ / V hop ly, ha thap diem tiep can, bo lenh cho thua; xem do thi o tab DU LIEU de tim doan ton thoi gian.'
        'GOI Y 2: ban tuan tu cap tung phoi (le cho R1, chan cho R2) va chi cap phoi tiep khi phoi truoc da duoc gap, ve Home sau moi mau -> luon co 1 robot dung cho. Cho 2 robot lam SONG SONG (cap phoi lien tuc OT#5 giu ON, chia phoi bang chan tram 1 OT#4) va doi san tren tram thay vi ve Home. Tham khao LAB_WORKCELL_AUTO / LAB_R2_AUTO.'
        'CACH CHAY: nap / sua job o CA 2 pendant (TP TU 1, TP TU 2), START TU 2 truoc roi START TU 1. Thoi gian chu ky = chu ky cua TU 1 (TU 1 cho TU 2 xong lo: IN#11 OFF). Het lo: IN#12 ON.'
        sprintf('TIEU CHI: chay toi END khong alarm / va cham; >= 6 mau vao dung o khay (sai so <= 5 mm, tha <= 5 mm); thoi gian chu ky <= %.1f s (job mau: %.1f s).', lab3Target, lab3Baseline)
    };
    ex(3).starter = {};
    ex(4).title = 'BAI 4 - Xu ly su co cam bien';
    ex(4).desc = {
        'TINH HUONG: cam bien IN#1 (phoi o tram 1) bi hong - luon OFF (den I/O ghi "(LOI)"). Job BAI4_SU_CO hien tai se bi treo o lenh WAIT.'
        'MUC TIEU: sua job de phat hien loi: them T= cho WAIT, sau do JUMP *LOI IF IN#(1)=OFF; trong *LOI: tat bang tai (OT#3), bat den canh bao OT#(7), MSG thong bao, roi ket thuc (END) hoac PAUSE.'
        'CHAM: chay job o PLAY - 1 CYCLE (loi cam bien duoc gia lap suot bai), doi robot dung roi nhan CHAM DIEM.'
        'TIEU CHI: khong bi treo (dung bang END / PAUSE trong <= 20 s mo phong); robot khong bat hut OT#(1); OT#(7) duoc bat; bang tai OT#(3) da tat; khong alarm.'
    };
    ex(4).starter = {
        '/JOB'; '//NAME BAI4_SU_CO'; '//POS'
        'C00000=0.00,15.00,25.00,0.00,-10.00,0.00'
        'P000=220.0,-120.0,110.0,180.0,0.0,0.0'
        'P001=220.0,-120.0,49.0,180.0,0.0,0.0'
        'P002=-65.0,-265.0,95.0,180.0,0.0,0.0'
        'P003=-65.0,-265.0,30.0,180.0,0.0,0.0'
        '//INST'; 'NOP'
        ''' Chuyen mau tu tram 1 vao o 1 khay tram xep 1 - CHUA co xu ly loi cam bien'
        'SETROBOT 1'
        'MOVJ C00000 VJ=50.00'
        'DOUT OT#(3) ON'
        'DOUT OT#(4) ON'
        'PULSE OT#(5)'
        'WAIT IN#(1)=ON'
        'MOVJ P000 VJ=60.00'
        'MOVL P001 V=150.0'
        'DOUT OT#(1) ON'
        'WAIT IN#(2)=ON T=1.00'
        'MOVL P000 V=250.0'
        'MOVJ P002 VJ=60.00'
        'MOVL P003 V=150.0'
        'DOUT OT#(1) OFF'
        'MOVL P002 V=250.0'
        'MOVJ C00000 VJ=50.00'
        'DOUT OT#(4) OFF'
        'DOUT OT#(3) OFF'
        'END'};

    keys = {'jog', 'pick', 'cycle', 'fault'};
    for k = 1:numel(ex)
        ex(k).key = keys{k};
        ex(k).num = k;
    end

    intro = struct('title', 'BAI 0 - Lam quen: day & chay job dau tien', 'desc', {{
        'MUC TIEU: Lam quen Teach Pendant - tu day 1 job 2 diem cho R1 va chay thu an toan. Tra cuu them o tab HUONG DAN.'
        'B1. Kiem tra LCD: TEACH, SERVO: ON (xanh), ROBOT 1, COORD = JOINT, SPD = MED.'
        'B2. Khung JOG: bam - / + cua S, L, U de dua R1 sang tu the moi; xem goc khop tren LCD.'
        'B3. Tab JOB INFORM: bam "+ MOVJ" -> job co dong MOVJ C00000 (diem 1).'
        'B4. Chon COORD = WORLD, bam X+ / Z+ vai lan (di >= 20 mm), bam "+ MOVL" (diem 2).'
        'B5. Bam CHECK (phai bao CHECK OK). Bam CON TRO -> 0000, bam FWD tung buoc toi END.'
        'B6. Chuyen PLAY, CHU KY = 1 CYCLE, bam START. Toi END thi ve TEACH, bam CHAM DIEM.'
        'TIEU CHI: >= 2 lenh di chuyen; cac diem cach nhau >= 20 mm; CHECK khong loi; da chay thu FWD; PLAY toi END khong alarm.'
        }}, 'starter', {{'/JOB'; '//NAME BAI0_LAM_QUEN'; '//POS'; '//INST'; 'NOP'; 'END'}}, ...
        'key', 'intro', 'num', 0);
    ex = [intro, ex];
end
