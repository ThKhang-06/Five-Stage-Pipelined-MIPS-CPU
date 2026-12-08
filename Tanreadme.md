# CU và ALU Control

## Các tệp

| Tệp | Chức năng |
|---|---|
| `CU.bdf` | Sơ đồ cổng logic của CU, giải mã 21 lệnh. |
| `CU.bsf` | Symbol của CU. |
| `ALU_Control.bdf` | Sơ đồ cổng logic giải mã phép toán ALU. |
| `ALU_Control.bsf` | Symbol của ALU Control. |
| `CU_ALUControl.bdf` | Sơ đồ tổng, đã nối hai component. |
| `CU_ALUControl.qpf` | Tệp mở project Quartus. |
| `CU_ALUControl.qsf` | Cấu hình project và danh sách các tệp BDF. |
| `readme.md` | Hướng dẫn này. |

## Kết nối

- `Instruction[31..0]` đi vào CU.
- CU xuất `ALUOp[2..0]` sang ALU Control.
- `Instruction[5..0]` nối vào `Funct[5..0]` của ALU Control.
- ALU Control xuất `ALUControl[3..0]` để chọn phép toán ALU.

## Đầu ra của sơ đồ tổng

| Tín hiệu | Dùng để làm gì? |
|---|---|
| `RegDst` | `0` chọn rt, `1` chọn rd làm thanh ghi đích. |
| `ALUSrc[1..0]` | `00` lấy thanh ghi, `01` immediate mở rộng dấu, `10` immediate mở rộng 0. |
| `MemtoReg[1..0]` | Chọn dữ liệu ghi về: `00` ALU, `01` bộ nhớ, `10` HI, `11` LO. |
| `RegWrite` | Cho phép ghi tập thanh ghi. |
| `MemRead`, `MemWrite` | Cho phép đọc/ghi bộ nhớ dữ liệu. |
| `BranchEq`, `BranchNe` | Báo BEQ/BNE; kết hợp với kết quả so sánh để quyết định nhảy. |
| `Jump` | Báo lệnh J để chọn PC nhảy. |
| `OvflEn` | Cho phép xử lý tràn số cho ADD, SUB, ADDI. |
| `HiLoWrite` | Cho phép ghi HI/LO cho MULT/DIV. |
| `ALUControl[3..0]` | Chọn phép toán theo bảng dưới. |

| Mã ALUControl | Phép toán |
|---|---|
| `0000` | ADD |
| `0001` | SUB |
| `0010` | AND |
| `0011` | OR |
| `0100` | NOR |
| `0101` | SLT có dấu |
| `0110` | SLL |
| `0111` | SRL |
| `1000` | MULT |
| `1001` | DIV |

MFHI/MFLO chọn HI/LO tại WB, không dùng kết quả ALU.

