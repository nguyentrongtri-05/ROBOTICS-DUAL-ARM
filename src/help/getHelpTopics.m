function T = getHelpTopics()
% GETHELPTOPICS  Noi dung tab HUONG DAN: cac chu de co ban + tra cuu tung lenh INFORM.
%   T(k).title   - dong hien trong danh sach
%   T(k).body    - cell cac doan van
%   T(k).example - dong lenh vi du ('' neu khong co)
%   T(k).instr   - chi so trong getInstructionHelp (0 = chu de chung)

    T = struct('title', {}, 'body', {}, 'example', {}, 'instr', {});

    T(end+1) = topic('BAT DAU NHANH (nguoi moi)', {
        'Mo phong Teach Pendant YASKAWA YRC1000micro dieu khien 2 robot MotoMINI (R1 trai, R2 phai) trong phong thi nghiem nho: 2 bang tai, ban xoay Truc A, khay mau, may phan tich.'
        ''
        'CACH HOC DE NHAT: bam nut BAT DAU BAI 0 ben duoi (hoac tab THI NGHIEM > "BAI 0 - Lam quen" > BAT DAU BAI), lam theo 6 buoc trong mo ta roi bam CHAM DIEM.'
        ''
        'QUY TRINH LAP TRINH 1 JOB:'
        '1. Kiem tra LCD: che do TEACH, nut SERVO: ON mau xanh, khong co ALARM.'
        '2. Jog robot toi vi tri can day (khung 3. JOG; hoac tick "Jog phim" roi giu phim 1..6 / Q..Y).'
        '3. Tab JOB INFORM: bam + MOVJ (di chuyen tu do) hoac + MOVL (di thang) de ghi diem vao job.'
        '4. Chen lenh I/O, WAIT... bang o soan lenh: chon mau lenh, sua tham so, bam CHEN. Bam ? de xem cu phap lenh dang go.'
        '5. Bam CHECK de kiem tra loi. Bam CON TRO -> 0000 roi FWD tung buoc de chay thu cham.'
        '6. Chuyen PLAY, CHU KY = 1 CYCLE, bam START. Gap ALARM: doc thong bao, sua nguyen nhan, bam RESET.'
        ''
        'Tai lieu day du: file HUONG_DAN_SINH_VIEN.pdf (ban in) hoac HUONG_DAN_SINH_VIEN.md trong thu muc btl.'
        }, '', 0);

    T(end+1) = topic('GIAO DIEN TEACH PENDANT', {
        '1. HE THONG: E-STOP, SERVO, khoa TEACH / PLAY, START / HOLD, chon robot R1 / R2, he toa do (COORD), toc do tay (SPD), override (OVR).'
        '2. LCD: thong bao trang thai, 6 goc khop, toa do TCP, I/O, thong tin chay job. Nut RESET xoa alarm.'
        '3. JOG: nut - / + tung khop S L U R B T (hoac keo thanh truot / go goc), ban xoay EXTA, nut X- .. Rz+ (jog De-cac), hut OT#1, HOME, bang tai, cap phoi.'
        ''
        'CAC TAB: JOB INFORM (soan va chay job), I/O (dau ra / dau vao, cua an toan), BIEN (bien vi tri C/P, thanh ghi), SETUP (TOOL, USER#1, HOME, an toan), DU LIEU (ghi du lieu, ve do thi, CSV), THI NGHIEM (bai tap cham diem), ALARM / LOG, HUONG DAN.'
        ''
        'KHONG GIAN 3D: keo chuot = xoay, lan chuot = zoom, double-click = goc ISO. Nut AN PENDANT / phim F2: an Teach Pendant de khung 3D to toan man hinh (bam lai de hien). Truc X do, Y xanh la, Z xanh duong. Tick "Duong day diem" de xem quy dao cua job.'
        }, '', 0);

    T(end+1) = topic('TEACH / PLAY & AN TOAN', {
        'TEACH: nguoi van hanh dieu khien - jog, day diem, sua job, chay thu tung lenh bang FWD / BWD (toc do theo SPD).'
        'PLAY: robot tu chay job khi bam START (toc do theo VJ / V nhan OVR). Khong jog, khong sua job.'
        ''
        'SERVO OFF hoac E-STOP: robot khong the chuyen dong. E-STOP dung moi thu va ngat servo: bam RESET E-STOP roi SERVO ON.'
        'Cua an toan (IN#7): mo cua khi dang PLAY -> AL1001, robot dung. Dong cua o tab I/O.'
        'ALARM: robot dung ngay. Doc ma loi tren LCD hoac tab ALARM / LOG, khac phuc nguyen nhan roi bam RESET.'
        'Phat hien va cham: R1 - R2, moi truong (ban, bang tai, Truc A, khay, ngan keo May PT, vach kinh, phoi...), vung giao thoa quanh Truc A. Jog bi chan hoac job bao AL400x. Bat / tat o tab SETUP.'
        ''
        'KHAY & MAY PHAN TICH: khay day 6/6 thi robot hut TAY CAM CAM (thanh mau cam tren khay) de dua khay len NGAN KEO May PT. Hut duoc khi dau hut cham mat tren tay cam (lech ngang <= 5 mm, doc tay cam <= 40 mm, Z -4..+5 mm).'
        'Dat khay dung cho: lech <= 6 mm, xoay <= 5 deg, tha <= 8 mm. PULSE OT#(6) khi khay nam tren ngan keo -> ngan keo dong, may phan tich (IN#8 OFF), xong tra khay rong ra (IN#8 ON). Robot dua khay rong ve tram (IN#6 ON).'
        'Job LAB_R2_SUB (R2, chay song song cung job mau LAB_WORKCELL_AUTO) lam tu dong buoc nay (nhan *RACKFULL, diem P012..P015). Khay bi roi / nam lech: hut lai tay cam hoac bam XOA KHAY LAB (tab I/O).'
        ''
        'TRAM QUET MA VACH (Bang tai 2): mau di qua cong quet -> den tren cong xanh = doc nhan OK (IN#9 ON), do = loi nhan (IN#9 OFF). Ket qua giu toi khi cap phoi moi.'
        'Phoi thu 5, 10, 15... bi loi nhan (nhan mau toi tren than phoi). Nut MAU KE TIEP o tab I/O dat phoi cap tiep theo bi loi de tap.'
        'Mau loi: R2 bo vao THUNG LOAI (hop do sau bang tai 2, diem P016) thay vi xep vao khay. Job mau: JUMP *LOAIMAU IF IN#(9)=OFF.'
        ''
        'THOI QUEN TOT: luon chay thu job bang FWD voi SPD thap truoc khi PLAY; lan PLAY dau tien dat OVR 10 - 25%.'
        }, '', 0);

    T(end+1) = topic('HE TOA DO & JOG', {
        'JOINT: moi nut / phim dieu khien 1 khop: S, L, U, R, B, T = J1..J6 (trong JOINT, nut X..Rz cung la J1..J6).'
        'WORLD: TCP di theo truc X Y Z cua phong; Rx Ry Rz xoay dau hut quanh TCP.'
        'TOOL (TCP): theo truc cua dau hut, Z tool = huong hut. Huu ich khi tien / lui vuong goc voi vat.'
        'USER#1: he toa do gan voi ban lam viec (cai dat o tab SETUP). Bai 1 dung he nay.'
        ''
        'SPD (toc do tay) moi lan bam: INCH 0.2 deg / 0.5 mm, LOW 1 deg / 2 mm, MED 3 deg / 6 mm, HIGH 6 deg / 12 mm. Dung INCH khi tinh chinh.'
        'Jog phim (tick o khung JOG): 1..6 = truc +, Q W E R T Y = truc -, 7 / U = EXTA +/-, ESC = HOLD. F2 = an/hien Teach Pendant.'
        'HOME POS: dua robot dang chon ve tu the Home.'
        }, '', 0);

    T(end+1) = topic('CAU TRUC FILE JOB .JBI', {
        '/JOB                       <- dau file'
        '//NAME TEN_JOB             <- ten job'
        '//POS                      <- khai bao bien vi tri'
        'C00000=0.00,15.00,25.00,0.00,-10.00,0.00'
        'P000=220.0,-100.0,110.0,180.0,0.0,0.0'
        '//INST                     <- bat dau phan lenh'
        'NOP                        <- dong 0000, luon la NOP'
        'SETROBOT 1'
        'MOVJ C00000 VJ=50.00'
        'END                        <- dong cuoi, luon la END'
        ''
        'Danh sach trong tab JOB INFORM chi hien phan lenh, danh so tu 0000. Bien vi tri xem / sua o tab BIEN. CHE DO TEXT cho phep sua toan bo file.'
        'Chu hoa / chu thuong deu duoc. Moi dong 1 lenh.'
        }, '', 0);

    T(end+1) = topic('BIEN C / P, TOC DO, THANH GHI', {
        'Cxxxxx (vd C00001) = 6 goc khop S L U R B T (deg): robot ve dung tu the da day. Nut + MOVJ, + MOVL, + MOVC tao bien C.'
        'Pxxx (vd P001) = X, Y, Z (mm) va Rx, Ry, Rz (deg) cua TCP theo WORLD (hoac USER#1 neu job dang UF#(1)). Nut + MOVL P tao bien P.'
        'Ghi diem truc tiep trong lenh: MOVL X=220 Y=-100 Z=60 V=100 (truc khong ghi giu nguyen gia tri hien tai).'
        ''
        'VJ = % toc do khop toi da (1..100), dung cho MOVJ. V = toc do TCP mm/s, dung cho MOVL / MOVC / IMOV. Bo trong: VJ=25, V=100.'
        ''
        'Thanh ghi: I000..I099 so nguyen, B000..B099 byte, R000..R099 so thuc. Xem / gan o tab BIEN.'
        'MODIFY POS: dua con tro toi dong MOVx, jog robot toi vi tri moi, bam MODIFY POS de ghi de diem cua dong do.'
        }, '', 0);

    T(end+1) = topic('DAY DIEM & SUA JOB', {
        'Lenh moi luon duoc chen SAU dong con tro (dong dang chon trong danh sach).'
        '+ MOVJ / + MOVL / + MOVC / + MOVL P: ghi tu the hien tai cua robot dang chon. O VJ=, V=, PL ben canh dat toc do cho lenh moi.'
        'O soan lenh: chon mau lenh hoac go lenh, bam CHEN (chen sau con tro) hoac SUA (thay dong con tro). Bam ? de xem cu phap lenh dang go.'
        'XOA DONG, DONG LEN / XUONG, UNDO de sua nhanh.'
        ''
        'CHECK bao 2 loai: LOI (job khong chay duoc) va CANH BAO (chay duoc nhung de gap su co, vd WAIT khong co T=). Chi tiet o tab ALARM / LOG.'
        'NEW: tao job moi. SAVE .JBI / LOAD .JBI: luu / mo file. MAU LAB: nap job mau cua phong thi nghiem de tham khao.'
        }, '', 0);

    T(end+1) = topic('CHAY JOB: FWD / BWD / START', {
        'TEACH - FWD: chay 1 lenh tai con tro roi dung (chay thu an toan). BWD: lui ve diem di chuyen phia truoc.'
        'PLAY - START: chay tu dong tu dong con tro. CHU KY: STEP (1 lenh), 1 CYCLE (toi END), AUTO (lap lien tuc, dung bang HOLD).'
        'HOLD: dung tam; START / FWD de chay tiep tu dong dang dung. CON TRO -> 0000 de chay lai tu dau.'
        'OVR (PLAY) giam toc do toan job. SPD (TEACH) quyet dinh toc do FWD / BWD.'
        ''
        'Dong ho mo phong buoc 20 ms: thoi gian chu ky khong phu thuoc may tinh nhanh hay cham. Tab DU LIEU de chay nhanh 2x / 5x / toi da va ve do thi.'
        }, '', 0);

    T(end+1) = topic('2 ROBOT SONG SONG: PSTART / PWAIT', {
        'Mot job chay tung dong -> SETROBOT 1 / SETROBOT 2 trong cung job lam 2 robot THAY PHIEN nhau.'
        'Muon 2 robot lam cung luc: viet job rieng cho R2, job chinh goi PSTART JOB:<TEN> SUB1 -> job do chay SONG SONG tren task con SUB1.'
        'Task con co con tro, CALL, SETROBOT, UF#, SFTON rieng. Robot ban dau: dong ///GROUP1 RB2 trong file job (mac dinh SUB1 -> R2).'
        'Dong bo bang bien dung chung: R1 xong viec -> SET B001 1; R2: WAIT B001=1, lam xong -> SET B001 0.'
        'PWAIT SUB1: job chinh cho SUB1 toi END. Job chinh toi END cung tu cho moi task con.'
        'Moi robot / Truc A chi do 1 task dieu khien (AL4004). Vung giao thoa Truc A van kiem tra (AL4002): chi bao robot kia SAU KHI da ra khoi vung.'
        'Task con chi chay o PLAY (TEACH/FWD bo qua PSTART). Dong mau tim duoi tab JOB INFORM hien lenh dang chay cua SUB1.'
        'Job mau: LAB_WORKCELL_AUTO (R1, job chinh) + LAB_R2_SUB (R2). Ban tuan tu: LAB_WORKCELL_SEQ.'
        }, 'PSTART JOB:LAB_R2_SUB SUB1', 0);

    T(end+1) = topic('MA ALARM THUONG GAP', {
        'AL1001  Cua an toan mo (IN#7 = OFF) khi PLAY -> dong cua o tab I/O.'
        'AL2001  Lenh hoac dieu kien sai cu phap -> bam CHECK, doc goi y, bam ? de xem dang dung.'
        'AL2002  JUMP toi nhan khong ton tai -> them dong *NHAN.'
        'AL2003  Bien vi tri chua khai bao -> day diem bang + MOVJ / + MOVL hoac khai bao o //POS.'
        'AL2004  CALL JOB khong tim thay file .JBI cua job con.'
        'AL2005  Chia cho 0.'
        'AL3001  Diem ngoai tam voi cua robot -> dua diem lai gan robot.'
        'AL3002  Diem vuot gioi han mem cua khop.'
        'AL4001  Nguy co va cham R1 - R2.'
        'AL4002  Vung giao thoa Truc A dang bi robot kia chiem.'
        'AL4003  Va cham moi truong (ban, bang tai, khay, vach kinh...) -> nang diem tiep can / doi quy dao.'
        'AL2006  PSTART khi SUBn dang chay (them PWAIT SUBn truoc), hoac PSTART / PWAIT nam trong job con.'
        'AL4004  Hai task (job chinh / SUBn) cung dieu khien 1 robot hoac Truc A.'
        'AL5001  CALL JOB long nhau qua 8 cap.'
        ''
        'Sau khi sua nguyen nhan: bam RESET (canh LCD hoac tab ALARM / LOG).'
        }, '', 0);

    T(end+1) = topic('KHAC BIET VOI PENDANT THAT', {
        'Mo phong da don gian hoa mot so diem - can luu y khi chuyen sang robot that:'
        '- Pendant that co cong tac ENABLE 3 vi tri o mat sau: phai giu o vi tri giua thi moi jog / FWD duoc. Mo phong khong co cong tac nay.'
        '- Diem day trong job that (C00000) thuong luu theo xung encoder; o day luu goc khop (deg) cho de doc. Tren may that, P000.. la bien vi tri toan cuc.'
        '- Tren may that, day diem gom: chon lenh (MOVJ...) > chinh toc do > INSERT > ENTER. O day gop thanh nut + MOVJ / + MOVL.'
        '- MOVC that dung 3 diem MOVC lien tiep; o day diem dau cua cung la vi tri hien tai.'
        '- PL (do muot) duoc chap nhan nhung chua mo phong: robot luon dung dung tai diem.'
        '- Robot that co quan tinh va sai so: luon chay thu cham (FWD, OVR thap) truoc khi chay toc do cao.'
        }, '', 0);

    H = getInstructionHelp();
    lst = cell(2 * numel(H), 1);
    lst(1:2:end) = {H.name};
    lst(2:2:end) = cellfun(@(x) ['      ', x], {H.syntax}, 'UniformOutput', false);
    T(end+1) = topic('===== TAP LENH INFORM III =====', [
        {'Chon 1 lenh trong danh sach ben trai de xem giai thich va vi du. Trong tab JOB INFORM, bam ? de mo dung lenh dang go.'; ''}
        lst(:)
        ], '', 0);
    for k = 1:numel(H)
        body = [{['CU PHAP:  ', H(k).syntax]; ''}; H(k).desc(:); {''; ['VI DU:  ', H(k).example]}];
        T(end+1) = topic(['   ', H(k).name], body, H(k).example, k); %#ok<AGROW>
    end
end

function t = topic(title, body, example, instr)
    t = struct('title', title, 'body', {body}, 'example', example, 'instr', instr);
end
