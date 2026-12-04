function T = getHelpTopics()
% GETHELPTOPICS  Noi dung tab HUONG DAN: cac chu de co ban + tra cuu tung lenh INFORM.
%   T(k).title   - dong hien trong danh sach
%   T(k).body    - cell cac doan van
%   T(k).example - dong lenh vi du ('' neu khong co)
%   T(k).instr   - chi so trong getInstructionHelp (0 = chu de chung)

    T = struct('title', {}, 'body', {}, 'example', {}, 'instr', {});

    T(end+1) = topic('BAT DAU NHANH (nguoi moi)', {
        'Mo phong phong thi nghiem nho voi 2 robot MotoMINI, MOI ROBOT 1 tu dieu khien YRC1000micro + Teach Pendant rieng: TU 1 = R1 (trai), TU 2 = R2 (phai). Them 1 bang tai chung (cap phoi, cong quet ma, chan tram 1), 4 khay mau, 2 thung loai, May phan tich 2 dau vao.'
        'Chon pendant dang cam o o "TP TU 1 / TP TU 2" tren thanh he thong. Moi tu co job, che do TEACH/PLAY, OVR, bien rieng; 2 tu chi noi voi nhau bang day I/O (OT#9/10 -> IN#10/11 cua tu kia).'
        'SAN XUAT THEO LO (job mau MAU LAB): bang tai chung -> quet ma -> TRAM 1 (R1, chan OT#4) hoac TRAM 2 (R2, cuoi bang). R1 va R2 doi dien, quay lung ve bang tai; moi robot co khay, thung loai, dau vao May PT rieng o phia minh.'
        ''
        'CACH HOC DE NHAT: bam nut BAT DAU BAI 0 ben duoi (hoac tab THI NGHIEM > "BAI 0 - Lam quen" > BAT DAU BAI), lam theo 6 buoc trong mo ta roi bam CHAM DIEM.'
        ''
        'QUY TRINH LAP TRINH 1 JOB:'
        '1. Kiem tra LCD: che do TEACH, nut SERVO: ON mau xanh, khong co ALARM.'
        '2. Jog robot toi vi tri can day (khung 3. JOG: nhap = 1 buoc, giu nut = jog lien tuc; hoac tick "Jog phim" roi giu phim 1..6 / Q..Y).'
        '3. Tab JOB INFORM: bam + MOVJ (di chuyen tu do) hoac + MOVL (di thang) de ghi diem vao job.'
        '4. Chen lenh I/O, WAIT... bang o soan lenh: chon mau lenh, sua tham so, bam CHEN. Bam ? de xem cu phap lenh dang go.'
        '5. Bam CHECK de kiem tra loi. Bam CON TRO -> 0000 roi FWD tung buoc de chay thu cham.'
        '6. Chuyen PLAY, CHU KY = 1 CYCLE, bam START. Gap ALARM: doc thong bao, sua nguyen nhan, bam RESET.'
        ''
        'Tai lieu day du: file HUONG_DAN_SINH_VIEN.pdf (ban in) hoac HUONG_DAN_SINH_VIEN.md trong thu muc btl.'
        }, '', 0);

    T(end+1) = topic('GIAO DIEN TEACH PENDANT', {
        '1. HE THONG: E-STOP, SERVO, khoa TEACH / PLAY, START / HOLD, chon pendant TU 1 (R1) / TU 2 (R2), he toa do (COORD), toc do tay (SPD), override (OVR).'
        '2. LCD: thong bao trang thai, 6 goc khop, toa do TCP, I/O, thong tin chay job. Nut RESET xoa alarm.'
        '3. JOG: nut - / + tung khop S L U R B T (hoac keo thanh truot / go goc), nut X- .. Rz+ (jog De-cac), hut OT#1, HOME, BANG TAI (OT#3), CHAN T1 (OT#4), CAP PHOI (1 phoi); dong vang ghi so mau + vi tri 4 khay va so phoi da cap cua lo (LO n/30).'
        ''
        'CAC TAB: JOB INFORM (soan va chay job), I/O (dau ra / dau vao, cua an toan), BIEN (bien vi tri C/P, thanh ghi), SETUP (TOOL, USER#1, HOME, an toan), DU LIEU (ghi du lieu, ve do thi, CSV), THI NGHIEM (bai tap cham diem), ALARM / LOG, HUONG DAN.'
        ''
        'KHONG GIAN 3D: keo chuot = xoay, lan chuot = zoom, double-click = goc ISO. Nut AN PENDANT / phim F2: an Teach Pendant de khung 3D to toan man hinh (bam lai de hien). Truc X do, Y xanh la, Z xanh duong. Tick "Duong day diem" de xem quy dao cua job.'
        'Nut DONG HOC / phim F3: bat / tat bang DH - FK - IK - Jacobi - diem ky di (xem chu de DONG HOC).'
        }, '', 0);

    T(end+1) = topic('TEACH / PLAY & AN TOAN', {
        'TEACH: nguoi van hanh dieu khien - jog, day diem, sua job, chay thu tung lenh bang FWD / BWD (toc do theo SPD).'
        'PLAY: robot tu chay job khi bam START (toc do theo VJ / V nhan OVR). Khong jog, khong sua job.'
        ''
        'SERVO OFF hoac E-STOP: robot khong the chuyen dong. E-STOP dung moi thu va ngat servo: bam RESET E-STOP roi SERVO ON.'
        'Cua an toan (IN#7): mo cua khi dang PLAY -> AL1001, robot dung. Dong cua o tab I/O.'
        'ALARM: robot dung ngay. Doc ma loi tren LCD hoac tab ALARM / LOG, khac phuc nguyen nhan roi bam RESET.'
        'Phat hien va cham: R1 - R2, moi truong (ban, bang tai, cong quet ma, 2 khay, thung loai, ngan keo May PT, vach kinh, phoi...), vung giao thoa tren bang tai giua 2 tram gap. Jog bi chan hoac job bao AL400x. Bat / tat o tab SETUP.'
        ''
        'BO TRI: bang tai doc +Y tai X = 220 mm: cap phoi (Y -450) -> cong quet ma (Y -330) -> TRAM 1 (Y -120, chan bat len khi OT#4 ON, IN#1, R1 gap) -> TRAM 2 (Y 120, cuoi bang, IN#5, R2 gap).'
        '4 KHAY: phia R1 - A1 o TRAM XEP 1 (dang xep, IN#4 = rong), A2 o CUA RA 1 May PT (du phong); phia R2 - B1 o TRAM XEP 2 (IN#6 = rong), B2 o CUA RA 2. O 1: tram xep 1 X -65 Y -265, tram xep 2 X 425 Y 265 (khay quay 180 deg); tha mau o Z = 30 mm.'
        'O KHAY: I010 so o, I011 so cot, R010 / R011 buoc o (mm, tram xep 2 am) - chuong trinh ghi san truoc moi START. O I002 (dem tu 0): cot = I002 mod I011, hang = I002 / I011 -> SETE P020, SFTON P020.'
        'DOI KHAY (khay day 6/6): WAIT IN#(8)=ON (dau vao May PT cua tu trong, cua ra co khay rong) -> hut TAY CAM (thanh mau cam) khay day -> dat len NGAN KEO dau vao -> PULSE OT#(6) (TU 1) / OT#(8) (TU 2) -> hut khay rong o cua ra dat vao tram xep, SET I002 0. May PT tu phan tich (1.5 + 4 + 1.5 s) roi day khay rong ra cua ra.'
        'Hut tay cam: lech ngang <= 5 mm, doc tay cam <= 40 mm, Z -4..+5 mm. Dat len ngan keo: lech <= 6 mm, xoay <= 5 deg, tha <= 8 mm. R2 mang khay sat May PT phai MOVL (MOVJ -> khay cat vao may, AL4003). Khay roi / lech: hut lai hoac bam XOA 4 KHAY LAB (tab I/O).'
        ''
        'CAP PHOI (OT#5, TU 1): giu ON -> 1 phoi moi 0.9 s toi du lo (30 phoi); suon len -> cap ngay 1 phoi. Dau bang tai con phoi -> khong cap them. IN#12 = HET LO (da cap du + khong con phoi tren bang tai); bat lai OT#5 -> lo moi.'
        'CHIA PHOI: R1 ranh -> OT#(4) ON, phoi dung o tram 1 cho R1. Gap xong: tram 2 trong (IN#5 OFF) -> ha chan, phoi sau chay toi tram 2 cho R2; tram 2 con phoi -> giu chan, phoi xep hang cho R1 (tu can tai).'
        ''
        'CONG QUET MA VACH: phoi di qua -> den tren cong xanh = doc nhan OK, do = loi nhan. IN#9 cua TU 1 = ket qua cua phoi o tram 1 (IN#1 ON), IN#9 cua TU 2 = phoi o tram 2 (IN#5 ON); tram trong -> ket qua lan quet gan nhat.'
        'Phoi thu 5, 10, 15... cua lo bi loi nhan (nhan mau toi tren than phoi). Nut MAU KE TIEP o tab I/O dat phoi cap tiep theo bi loi de tap.'
        'Mau loi: bo vao THUNG LOAI cua robot (R1: thung loai 1, diem P004; R2: thung loai 2, diem P015). Job mau: DIN B002 IN#(9) khi phoi dung o tram, gap len roi JUMP *LOAIMAU IF B002=0.'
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
        'Jog phim (tick o khung JOG): 1..6 = truc +, Q W E R T Y = truc -, ESC = HOLD. F2 = an/hien Teach Pendant, F3 = bang DONG HOC.'
        'HOME POS: dua robot dang chon ve tu the Home.'
        }, '', 0);

    T(end+1) = topic('DONG HOC: DH / FK / IK / JACOBI', {
        'Nut DONG HOC (goc tren phai khung 3D) hoac phim F3: bang dong hoc cua robot dang chon, cap nhat theo thoi gian thuc. He hien thi = USER#1 neu COORD = USER#1, con lai WORLD.'
        ''
        'DH: bang Denavit-Hartenberg chuan, A_i = Rz(theta).Tz(d).Tx(a).Rx(alpha), theta_i = +/- q_i + offset (goc 0 cua Yaskawa khac goc 0 DH). Chon A_i de xem tung ma tran. Dong kiem tra: FK theo DH trung FK mo phong.'
        'FK (q -> T): goc khop, ma tran T_TCP 4x4, vi tri X Y Z (mm) va huong Rx Ry Rz (deg).'
        'IK (T -> q): nhap X Y Z Rx Ry Rz (hoac LAY TCP HIEN TAI), bam GIAI IK. IK so (Gauss-Newton tat dan tren Jacobi), seed = tu the hien tai -> chon nghiem gan nhat. DI TOI (MOVJ) dua robot toi nghiem (TEACH).'
        'JACOBI: J 6x6 tai TCP, [v; w] = J . dq/dt. Hang v (mm/rad), hang w (rad/rad). det(J), w = sqrt(det(J.J''T)), cond(J).'
        'KY DI: det(J) = 0. CO TAY: truc R // truc T (B = 90 deg); KHUYU: tay tren // tay duoi (U = 90 deg); VAI: tam co tay tren truc S. Mau xanh / vang / do = xa / gan / tai ky di.'
        ''
        'Gan diem ky di, MOVL / MOVC doi 1 khop quay rat nhanh -> alarm AL3003. MOVJ khong bi vi noi suy goc khop (nhung duong TCP la duong cong).'
        'Job minh hoa: JOB_MAU/VD07_KY_DI_MOVL.JBI (bao AL3003) va VD07_KY_DI_MOVJ.JBI (chay binh thuong).'
        }, '', 0);

    T(end+1) = topic('JOB MAU (thu muc JOB_MAU)', {
        'Thu vien job theo bo tri hien tai, 4 bac tu 1 robot le len ca phong. LOAD .JBI tren DUNG pendant (job R1 -> TP TU 1, job R2 -> TP TU 2).'
        'CHECK -> CON TRO -> 0000 -> FWD tung buoc, roi PLAY / 1 CYCLE / START. Chi tiet: JOB_MAU/README.md.'
        ''
        'BAC 1 - MOT ROBOT, CHUYEN DONG'
        'VD01_R1_DI_CHUYEN     R1: MOVJ / MOVL / IMOV qua tram 1 va khay tram xep 1.'
        'VD02_R2_DI_CHUYEN     R2 tren TU 2 (TU 1 de TEACH).'
        'VD03_VONG_LAP         Vong lap co dem: SET / INC / JUMP ... IF.'
        'VD04_MOVC_CUNG_TRON   Duong tron bang 2 cung MOVC.'
        'VD05_USER_FRAME       Diem theo he USER#1 (UF#(1) / UF#(0)).'
        'VD06_SFTON_LUOI_KHAY  Cham moi o khay: day 1 o, o khac tinh tu I010/I011/R010/R011 + SFTON.'
        'VD07_KY_DI_MOVL / _MOVJ  MOVL qua diem ky di co tay (AL3003) so voi MOVJ.'
        ''
        'BAC 2 - MOT ROBOT + THIET BI'
        'VD08_R1_GAP_DAT       Cap phoi, chan tram 1, gap, doc ma vach -> khay / thung loai, xu ly loi.'
        'VD09_R1_DOI_KHAY      R1 doi khay voi May PT (IN#8, PULSE OT#6).'
        'VD10_R2_DOI_KHAY      R2 doi khay voi May PT (IN#8, PULSE OT#8), MOVL sat may.'
        ''
        'BAC 3 - JOB CON (KY NANG)'
        'VD11_CALL_JOB_CON     CALL job con VD11_CHAM_DIEM + job co san LAB_HOME.'
        'KN_R1_GAP_TRAM1 / KN_R1_DAT_KHAY / KN_R1_BO_THUNG / KN_R1_DOI_KHAY   ky nang R1 (TU 1).'
        'KN_R2_GAP_TRAM2 / KN_R2_DAT_KHAY / KN_R2_BO_THUNG / KN_R2_DOI_KHAY   ky nang R2 (TU 2).'
        'VD12_R1_TRAM_DON      R1 chay MOT MINH ca lo chi bang CALL cac KN_R1_*.'
        ''
        'BAC 4 - PHOI HOP'
        'VD13_TU1/TU2_LIEN_DONG  2 tu bat tay 4 buoc qua OT#9 -> IN#10.'
        'VD14_TU2_R2_TRAM2 + VD14_TU1_BANGTAI  R2 chay mot minh ca lo, TU 1 chi chay bang tai.'
        'VD15_PSTART_CAPPHOI + VD15_CAPPHOI_SUB  Da nhiem trong TU 1 (PSTART / PWAIT).'
        'VD16_TU1_TOAN_PHONG + VD14_TU2_R2_TRAM2  Ca phong ghep tu ky nang (nhu LAB_WORKCELL_AUTO).'
        'Cap 2 tu: nap job TU 2 tren TP TU 2 -> PLAY + START truoc, roi job TU 1 tren TP TU 1 -> PLAY + START.'
        ''
        'QUY UOC KY NANG: vao B023 (1 = R1 chia phoi cho R2); ra B020 (1 da hut phoi, 0 het lo), B021 (ma vach tot).'
        'I001 loai, I002 o khay tiep, I003 tot. Diem: job chinh P000-P049, ky nang R1 P100-P120, R2 P150-P170.'
        'Bien tam ky nang I024-I026, R024-R025. Loi trong ky nang: den OT#7 + MSG + PAUSE, sua xong START de thu lai.'
        ''
        'Thu nhanh xu ly loi o VD08: tab I/O -> FORCE IN#1 = OFF roi chay lai.'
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

    T(end+1) = topic('2 TU DIEU KHIEN & PSTART / PWAIT', {
        'Moi robot co tu dieu khien YRC1000micro + Teach Pendant rieng (giong phong thi nghiem that): TU 1 = R1 + bang tai, chan tram 1, cap phoi, dau vao 1 May PT; TU 2 = R2 + dau vao 2 May PT.'
        'Chon pendant: o "TP TU 1 / TP TU 2" tren thanh he thong (doi duoc ca khi TU 1 dang chay: job TU 1 chay tiep NEN tu lenh dang do; tru khi FWD/BWD, STEP hoac co task PSTART - HOLD truoc). Moi tu co job, che do, OVR, chu ky, bien I/B/R/P rieng.'
        'Job TU 1 chi dieu khien R1; job TU 2 chi dieu khien R2. SETROBOT / I/O cua tu kia -> AL2007 / AL2008 (CHECK bao truoc).'
        ''
        'HAI TU BAT TAY BANG DAY I/O: OT#9 / OT#10 cua tu nay noi vao IN#10 / IN#11 cua tu kia. Khong co bien dung chung giua 2 tu.'
        'Bat tay 4 buoc: tu A bat OT#9 (yeu cau) -> tu B thay IN#10 ON, lam viec, bat OT#9 (xong) -> tu A ha OT#9 -> tu B thay IN#10 OFF, ha OT#9. Vi du: JOB_MAU/VD13_TU1_LIEN_DONG + VD13_TU2_LIEN_DONG.'
        'Chay 2 tu: pendant TU 2 -> PLAY -> START (TU 2 chay nen), roi pendant TU 1 -> PLAY -> START. Tab I/O hien I/O nhin tu tu dang cam; I/O cua tu kia ghi [TU k], ve mo.'
        ''
        'DA NHIEM TRONG 1 TU: PSTART JOB:<TEN> SUB1 chay job <TEN> SONG SONG tren task con cua CUNG TU (o day: TU 1, vd task con chay bang tai + chan tram 1 + cap phoi trong luc R1 gap - JOB_MAU/VD15_PSTART_CAPPHOI).'
        'Task con co con tro, CALL, UF#, SFTON rieng; dung chung bien I/B/R voi job chinh cua tu. Dong bo bang bien: task nay SET B010 1, task kia WAIT B010=1 roi SET B010 0.'
        'Doc nhieu bien dung chung: task kia co the chen giua 2 lenh -> doc theo thu tu an toan hoac dung 1 bien.'
        'PWAIT SUB1: job chinh cho SUB1 toi END. Job chinh toi END cung tu cho moi task con. Moi truc chi do 1 task dieu khien (AL4004).'
        'Task con chi chay o PLAY (TEACH/FWD bo qua PSTART). Dong mau tim duoi tab JOB INFORM hien lenh dang chay cua task con / tu kia.'
        ''
        'Job mau (lo 30 phoi ~39.9 s, ~36 mau tot / phut): TU 1 LAB_WORKCELL_AUTO (bang tai, cap phoi, R1 o tram 1), TU 2 LAB_R2_AUTO (R2 o tram 2). Giua lo 2 tu KHONG cho nhau.'
        'Lien dong: OT#10 moi tu = dang chay lo (TU 2 cho IN#11 roi moi bat dau; TU 1 cho IN#11 OFF = TU 2 xong roi moi ket thuc). OT#9 cua TU 2 = R2 sap / dang doi khay -> TU 1 thay IN#10 ON thi giu chan tram 1.'
        'Ban tuan tu (Bai 3): TU 1 LAB_WORKCELL_SEQ + TU 2 LAB_SEQ_R2: cap tung phoi (le R1, chan R2), chi cap tiep khi phoi truoc da gap xong, ve Home sau moi mau, toc do thap.'
        }, 'DOUT OT#(9) ON', 0);

    T(end+1) = topic('MA ALARM THUONG GAP', {
        'AL1001  Cua an toan mo (IN#7 = OFF) khi PLAY -> dong cua o tab I/O.'
        'AL2001  Lenh hoac dieu kien sai cu phap -> bam CHECK, doc goi y, bam ? de xem dang dung.'
        'AL2002  JUMP toi nhan khong ton tai -> them dong *NHAN.'
        'AL2003  Bien vi tri chua khai bao -> day diem bang + MOVJ / + MOVL hoac khai bao o //POS.'
        'AL2004  CALL JOB khong tim thay file .JBI cua job con.'
        'AL2005  Chia cho 0.'
        'AL3001  Diem ngoai tam voi cua robot -> dua diem lai gan robot.'
        'AL3002  Diem vuot gioi han mem cua khop.'
        'AL3003  MOVL / MOVC di qua (gan) diem ky di: 1 khop can vuot toc do toi da -> dung MOVJ, hoac doi tu the / quy dao (xem bang DONG HOC, F3).'
        'AL4001  Nguy co va cham R1 - R2.'
        'AL4002  Vung giao thoa tren bang tai giua 2 tram gap dang bi robot kia chiem.'
        'AL4003  Va cham moi truong (ban, bang tai, khay, vach kinh...) -> nang diem tiep can / doi quy dao.'
        'AL2006  PSTART khi SUBn dang chay (them PWAIT SUBn truoc), hoac PSTART / PWAIT nam trong job con / job TU 2.'
        'AL2007  Job dung I/O khong noi vao tu cua no (vd TU 1 bat OT#(2) van hut R2) -> trao doi voi tu kia qua OT#9/10 -> IN#10/11.'
        'AL2008  Job dieu khien robot / truc cua tu kia (SETROBOT 2 trong job TU 1, SETROBOT 1 trong job TU 2) -> viet job rieng cho tu do.'
        'AL4004  Hai task (job chinh / SUBn) cung dieu khien 1 robot.'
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
        '- Moi tu that co pendant rieng (o day dung chung 1 khung pendant, doi bang o TP TU 1 / TU 2). Day I/O lien dong OT#9/10 -> IN#10/11 la gia dinh cua bai lab.'
        '- Lenh SETROBOT, MOVJ X=.. la lenh rieng cua mo phong (may that chon nhom truc bang ///GROUP).'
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
