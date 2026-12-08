# HANDOFF.md — Đồ án MIPS Pipeline 5 tầng (32-bit, 21 lệnh)

**Thư mục project chính:** `D:\TKLLS_PROJECT\MIPS_Pipeline` (Quartus II 13.0.1 Web Edition, Cyclone II, `.bdf`/`.bsf` + MegaWizard `.vhd`).  
**Lưu ý:** Các thư mục gốc cũ của đồng đội (`D:\CU_ALUControl` và `D:\Memory\Memory`) đã được gom vào `D:\TKLLS_PROJECT\MIPS_Pipeline`.

---

## 1. Mục tiêu và yêu cầu của dự án
- Thiết kế hoàn chỉnh CPU **MIPS Pipeline 5 tầng 32-bit** (`IF`, `ID`, `EX`, `MEM`, `WB`) trên Quartus II (`.bdf`), hỗ trợ **21 lệnh**:
  - **R-type (12):** `add`, `sub`, `and`, `or`, `nor`, `slt`, `sll`, `srl`, `mult`, `div`, `mfhi`, `mflo`
  - **I-type (8):** `addi`, `andi`, `ori`, `slti`, `lw`, `sw`, `beq`, `bne`
  - **J-type (1):** `j`
- Hỗ trợ xử lý đầy đủ **Data Hazard** (`Forwarding_unit`), **Load-Use Hazard** (`Hazard_detection_unit` Stall 1 chu kỳ), và **Control Hazard** (Flush cho `j`, `beq`, `bne`).
- Phần việc chính của người dùng: `PC_Stage`, 4 thanh ghi pipeline (`IF_ID`, `ID_EX`, `EX_MEM`, `MEM_WB`), `Forwarding_unit`, `Hazard_detection_unit`, `IMem`, `ALU`, các khối phụ trợ (`Sign_Extend`, `Zero_Extend`, `JumpAddr`, `BranchAdder`), và ghép file tổng `MIPS_Pipeline.bdf`.

---

## 2. Kiến trúc và cách hoạt động hiện tại
1. **IF:** `PC_Stage.bdf` (Mux 4-to-1 `NextPC` + `regs32` `PC` có `ENA = PCWrite` + `adder_32bit` tính `PC + 4`) -> `IMem.bdf` (`PC[6..2]` chọn 1 trong 32 lệnh) -> `IF_ID.bdf` (có `ENA = IF_ID_Write` và `Flush = IF_Flush` qua `mux2_32bit`).
2. **ID:** `CU.bdf` giải mã 21 lệnh; `RF32x32.bdf` đọc 2 port (`rs`, `rt`) và ghi ở **cạnh xuống `~CLK`**; `Sign_Extend` / `Zero_Extend`; `JumpAddr.bdf` tính địa chỉ `j`; `Hazard_detection_unit.bdf` phát hiện Load-Use Stall & điều khiển Flush/PCWrite -> chốt vào `ID_EX.bdf` (Data dùng `regs32`/`regs5`/`regs6` với `ENA = VCC`; 15 bit Control dùng `Regs1_Flush` với `Flush = ID_EX_Flush`).
3. **EX:** `Forwarding_unit.bdf` điều khiển 2 `mux3_32bit` (`FwdA`, `FwdB`); `ALUSrc` (`mux3_32bit`); `ALU_Control.bdf` + `ALU.bdf` (10 phép toán + `Zero` + `Ovfl_Trap` + `Hi_out`/`Lo_out`); `Special_Regs.bdf` (đặt ở EX, nhận `HiLo_ReadSel[1..0]` chuyển mã từ `MemtoReg_E[1..0]`); `EX_HiLo_Mux` (`mux2_32bit`); `BranchAdder.bdf` tính `BranchAddr` và `BranchTaken`; `RegDst` (`mux2_5bit`) -> chốt vào `EX_MEM.bdf`.
4. **MEM:** `DMem.bdf` (32 words, nhận `Address[6..2]`, `ByteEN[3..0] = 1111` từ `const_15_4bit`) -> chốt vào `MEM_WB.bdf`.
5. **WB:** `mux2_32bit` (`MemtoReg_W[0]`) chọn `ALUResult` hay `DMem.ReadData` -> `ResultW[31..0]` quay về `RF32x32.I[31..0]` và `FwdA`/`FwdB`.

---

## 3. Những file đã tạo hoặc chỉnh sửa, chức năng từng file
### Khối đã tạo & test/compile trong `D:\TKLLS_PROJECT\MIPS_Pipeline`:
- `Equal5Bits.bdf`/`.bsf`, `NotEqualZero5Bits.bdf`/`.bsf`: Bộ so sánh 5-bit bằng cổng logic (`XNOR`+`AND`, `OR`).
- `PC_Stage.bdf`/`.bsf` (+ `PC_StageWaveform.vwf`): Thanh ghi `PC` có `ENA`, `PC+4`, Mux 4-to-1 `NextPC`.
- `IF_ID.bdf` (+ `IF_ID.bsf` cần đảm bảo đã tạo): Thanh ghi pipeline IF/ID có `ENA` và `Flush`.
- `ID_EX.bdf`/`.bsf` (+ `regs6.bdf`/`.bsf`): Thanh ghi pipeline ID/EX (`Regs1_Flush` cho 15 bit control).
- `EX_MEM.bdf`/`.bsf`, `MEM_WB.bdf`/`.bsf`: Thanh ghi pipeline EX/MEM và MEM/WB.
- `Forwarding_unit.bdf`/`.bsf`: Xử lý EX Hazard (`10`) và MEM Hazard (`01`), chặn `$0`.
- `Hazard_detection_unit.bdf`/`.bsf`: Xử lý Load-Use Stall, Jump Flush, BranchTaken Flush (ưu tiên `BranchTaken` > `Stall`).
- `IMem.bdf` (+ `mux32_32bit`, `instr_0`..`instr_21`): Bộ nhớ lệnh 32-bit chứa sẵn 21 lệnh test theo chuẩn MIPS.
- `ALU.bdf` (+ `alu_add_sub`, `alu_slt_cmp` [SIGNED], `alu_zero_cmp`, `alu_sll`, `alu_srl`, `alu_mult` [SIGNED], `alu_div` [SIGNED], `mux16_32bit`, `logic32.v`, `zero31`): ALU 32-bit + MULT/DIV.
- `Sign_Extend`, `Zero_Extend`, `JumpAddr.bdf`/`.bsf`, `BranchAdder.bdf`/`.bsf`: Khối phụ Datapath.
- `MIPS_Pipeline.bdf`: File sơ đồ tổng (đang hoàn thiện Tầng 4 + Tầng 5).

### Khối của đồng đội đã có sẵn:
- `CU.bdf`/`.bsf`, `ALU_Control.bdf`/`.bsf`, `RF32x32.bdf`/`.bsf`, `DMem.bdf`/`.bsf`, `Special_Regs.bdf`/`.bsf`, `regs32`, `regs4`, `regs5`, `Regs1_Flush`.

---

## 4. Những công việc đã hoàn thành
- Gom project về 1 thư mục `D:\TKLLS_PROJECT\MIPS_Pipeline` và xóa 3 file project cũ (`CU_ALUControl.qpf/.qsf/.qws`).
- Tạo, Compile (`0 errors`) và test Waveform thành công: `PC_Stage`, `IF_ID`, `Forwarding_unit`, `Hazard_detection_unit`.
- Tạo và Compile (`0 errors`) thành công: `ID_EX`, `EX_MEM`, `MEM_WB`, `IMem`, `ALU`, `JumpAddr`, `BranchAdder`, `Sign_Extend`.
- Đã nối xong Tầng 1, Tầng 2, Tầng 3 trong `MIPS_Pipeline.bdf`.

---

## 5. Những quyết định kỹ thuật và cấu hình đã thống nhất
1. **Byte-addressed, Word-only:** `PC` tăng `+4`, `IMem` và `DMem` đều cắt bit `[6..2]` (bỏ 2 bit thấp `[1..0]`). `DMem.ByteEN[3..0]` nối cứng `1111` (`const_15_4bit`).
2. **`beq` / `bne` giải quyết tại tầng EX:** Dùng `ALU.Zero` + `BranchAdder` tại EX. Khi `BranchTaken = 1`, `Hazard_detection_unit` bật `IF_Flush = 1`, `ID_EX_Flush = 1`, và ép `PCWrite = 1`, `IF_ID_Write = 1` (ưu tiên `BranchTaken` cao hơn `Stall`).
3. **`Special_Regs` (`HI`/`LO`/Trap) đặt tại tầng EX:** `mult`/`div` ghi ở cuối EX; `mfhi`/`mflo` đọc ngay ở EX đưa qua `EX_HiLo_Mux` vào `EX_MEM` để `Forwarding_unit` forward bình thường.
4. **Chuyển mã `MemtoReg` -> `HiLo_ReadSel`:** `CU.MemtoReg` (`10=HI`, `11=LO`) khác với `Special_Regs.HiLo_ReadSel` (`01=HI`, `10=LO`, `11=Trap 48`), đã thêm mạch chuyển `HiLo_ReadSel[1] = MemtoReg_E[1] & MemtoReg_E[0]`, `HiLo_ReadSel[0] = MemtoReg_E[1] & ~MemtoReg_E[0]`.
5. **`RF32x32` ghi cạnh xuống (`~CLK`):** Tránh xung đột đọc/ghi cùng chu kỳ giữa WB và ID.
6. **`PC_Stage.mux4_32bit` (`Sel = {Jump, BranchTaken}`):** `data0x = PC+4`, `data1x = BranchAddr`, `data2x = JumpAddr`, `data3x = BranchAddr` (ưu tiên `BranchTaken` khi `Sel = 11`).

---

## 6. Những lỗi đang gặp và cách đã thử xử lý
- **Tên dây chứa dấu chấm `.` trong `MIPS_Pipeline.bdf`:** Người dùng đặt nhiều tên dây dạng `CU.Jump`, `ID_EX.Rs_out`, `Special_Regs.SpecOut[31..0]`, `EX_MEM.WriteReg_in[4..0]`... Chưa Compile `MIPS_Pipeline.bdf` để kiểm tra Quartus có chấp nhận dấu `.` hay báo lỗi cú pháp (nếu báo lỗi, chỉ cần đổi `.` thành `_`).
- **2 điểm nhỏ ở `EX_MEM` trong `MIPS_Pipeline.bdf`:**
  - `EX_MEM.MemtoReg_out[1..0]` đang đặt nhầm tên `MemtoReg_E[1..0]` (cần đổi thành `MemtoReg_M[1..0]`).
  - `EX_MEM.BranchTarget_in[31..0]` đang có bus chờ chưa nối tên (nối vào `constant_0` hoặc xóa bus chờ).
- **Lỗi cũ đã xử lý xong:** `alu_slt_cmp` từng bị set `UNSIGNED` (đã sửa thành `SIGNED`); `BranchAdder` từng lỗi `Width mismatch` ở `SignExtImm` (đã sửa input thành `SignExtImm[29..0]`).

---

## 7. Công việc còn dang dở, bước tiếp theo cần thực hiện
1. Hoàn thiện nối dây **Tầng 4 (MEM)** (`DMem` + `const_15_4bit` + `MEM_WB`) và **Tầng 5 (WB)** (`mux2_32bit` `MemtoReg` -> `ResultW[31..0]` quay về `RF32x32.I`, `FwdA`, `FwdB`, và `WriteReg_W`, `RegWrite_W` quay về `RF32x32`).
2. Sửa 2 chỗ nhỏ trên `EX_MEM` (`MemtoReg_M[1..0]` và `BranchTarget_in`).
3. Đặt `MIPS_Pipeline.bdf` làm **Top-Level Entity** và bấm **Compile** (nếu Quartus báo lỗi dấu `.` trong tên dây thì đổi hàng loạt `.` thành `_`).
4. Tạo `MIPS_Pipeline.vwf` chạy Functional Simulation kiểm tra toàn bộ CPU chạy chương trình 21 lệnh trong `IMem`.

---

## 8. Những lưu ý quan trọng để agent mới không sửa sai kiến trúc hiện tại
- **KHÔNG** dời `Special_Regs` về tầng WB (sẽ làm hỏng forwarding cho `mfhi`/`mflo`).
- **KHÔNG** dời `beq`/`bne` lên tầng ID (hiện toàn bộ `Hazard_detection_unit` và `EX_MEM` đang thiết kế cho Branch tại EX).
- **KHÔNG** sửa bên trong `CU.bdf`, `ALU_Control.bdf`, `RF32x32.bdf`, `DMem.bdf`, `Special_Regs.bdf` của đồng đội nếu không thật sự cần thiết — mọi chênh lệch giao diện (`~CLK` cho `RF32x32`, chuyển mã `MemtoReg` -> `HiLo_ReadSel`, `ByteEN = 1111`) đều đã xử lý ở Top-level.
- **KHÔNG** bỏ `SIGNED` ở `alu_slt_cmp`, `alu_mult`, `alu_div`.
