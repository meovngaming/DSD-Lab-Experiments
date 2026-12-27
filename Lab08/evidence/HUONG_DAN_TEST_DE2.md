# Hướng Dẫn Test Lab 8 (Pipelined RISC-V) Trên Kit Altera DE2 Cyclone II (`EP2C35F672C6`)

## 1. Danh sách file `.sof` đã biên dịch sẵn (Quartus II 9.0, 0 lỗi, 0 failed timing paths)

- **Chính (Lab 17 – Full 5-Stage Pipelined RISC-V Processor):**
  - `LAB8/LAB8_DE2.sof` (giống `LAB8/sof_bitstreams/LAB17_riscv.sof`)
  - Tài nguyên: `5,616 / 33,216 LEs (17%)`, `3,665 registers`, `Fmax = 71.13 MHz`, `0 failed timing paths`.
- **Các bài demo khối thành phần (nằm trong `LAB8/sof_bitstreams/`):**
  - `LAB0_demo.sof` — Lab 0: Switches → LEDR & HEX3..0 (`17 LEs`)
  - `LAB1_demo.sof` — Lab 1: Pipeline registers `flopenrc` & `floprc` (`88 LEs`)
  - `LAB2_demo.sof` — Lab 2: Extend unit (`48 LEs`)
  - `LAB3_demo.sof` — Lab 3: 3-bit signed ALU calculator (`27 LEs`)
  - `LAB5_demo.sof` — Lab 5: Main Decoder & ALU Decoder (`22 LEs`)

> **Cách nạp bằng Quartus II 9.0 Programmer:**
> 1. Cắm cáp USB-Blaster và bật nguồn kit DE2 (gạt công tắc nguồn `RUN/PROG` ở chế độ **`RUN`**).
> 2. Mở **Quartus II 9.0** → **Tools → Programmer** → chọn Hardware Setup = **USB-Blaster**.
> 3. Nhấn **Add File...** → chọn file `.sof` tương ứng (`LAB8_DE2.sof` hoặc trong `sof_bitstreams/`).
> 4. Tick chọn ô **Program/Configure** → nhấn **Start** (đợi 100% Successful).

---

## 2. Test nhanh các Demo Building Blocks (Labs 0, 1, 2, 3, 5) — để chụp hình báo cáo

### Lab 0 (`LAB0_demo.sof`)
- Gạt `SW[9:0] = 0000001010` (`SW3=1, SW1=1`, các SW khác = 0).
- **Kiểm tra:** `LEDR[3]` và `LEDR[1]` sáng; `HEX3..HEX0` hiện **`000A`**, `HEX5` hiện **`0`**.
- **Chụp Hình (Lab 0):** toàn bộ SW, LEDR và HEX3..0 = `000A`.

### Lab 1 (`LAB1_demo.sof`) — Pipeline Registers (`flopenrc` & `floprc`)
- Quy ước: `SW[5:0] = d`, `SW[8] = en`, `SW[9] = clear`, `KEY[0] = Reset`, `KEY[1] = STEP` (1 lần nhấn = 1 cạnh lên clock).
- Hiển thị: `HEX3..2 = d`, `HEX1..0 = flopenrc.q`, `LEDR[7:0] = floprc.q`, `LEDR[9] = en`, `LEDR[8] = clear`.
- **Trình tự test:**
  1. Nhấn **`KEY[0]`** (Reset) → `HEX1..0 = 00`, `LEDR[7:0] = 00`.
  2. Gạt `SW[8]=1` (en), `SW[9]=0` (clr), `SW[5:0]=000011` (`03`) → nhấn **`KEY[1]`** → `HEX3..0 = 0303`, `LEDR[7:0] = 03` (`LEDR[1:0]` sáng).
  3. **Test Stall:** Gạt `SW[8]=0` (en=0), `SW[5:0]=000101` (`05`) → nhấn **`KEY[1]`** → **`HEX3..0 = 0503`** (`flopenrc` giữ nguyên `03`!), còn `LEDR[7:0] = 05` (`floprc` nạp `05`). **Chụp hình tại đây!**
  4. **Test Clear > Enable:** Giữ `SW[8]=0`, gạt `SW[9]=1` (clr=1), `SW[5:0]=000111` (`07`) → nhấn **`KEY[1]`** → **`HEX3..0 = 0700`**, `LEDR[7:0] = 00` (clear ưu tiên hơn enable!).

### Lab 2 (`LAB2_demo.sof`) — Extend Unit
- Quy ước: `SW[5:2]` = chọn lệnh (0..9), `SW[1:0]` = `ImmSrc` (`00`=I, `01`=S, `10`=B, `11`=J). `HEX3..0 = ImmExt[15:0]`, `LEDR[9]` = bit dấu.
- **Các case tiêu biểu:**
  - `SW[5:2]=0001` (idx 1: `addi x7,x3,-9`), `SW[1:0]=00` → **`FFF7`**, `LEDR[9]=1`.
  - `SW[5:2]=0011` (idx 3: `sw x7,84(x3)`), `SW[1:0]=01` → **`0054`**, `LEDR[9]=0`.
  - `SW[5:2]=0111` (idx 7: `beq x2,x2,-4`), `SW[1:0]=10` → **`FFFC`**, `LEDR[9]=1`. **(Chụp hình tại đây!)**
  - Thử chọn sai định dạng cho idx 7: đổi `SW[1:0]=00` (I-type) → **`FFE2`**, `LEDR[9]=1`.
  - `SW[5:2]=1000` (idx 8: `jal x3,+8`), `SW[1:0]=11` → **`0008`**, `LEDR[9]=0`.

### Lab 3 (`LAB3_demo.sof`) — 3-bit Signed ALU Calculator
- Quy ước: `SW[2:0] = a` (−4..+3), `SW[5:3] = b` (−4..+3), `SW[8:6] = ALUControl` (`000`=add, `001`=sub, `010`=and, `011`=or, `101`=slt). `HEX3..0 = result[15:0]`, `LEDR[9] = zero`.
- **Các case kiểm tra (Table 3.1):**
  - `SW[8:0] = 000_010_011` (`3 + 2`) → `HEX3..0 = 0005`, `LEDR[9]=0`.
  - `SW[8:0] = 001_011_011` (`3 - 3`) → `HEX3..0 = 0000`, `LEDR[9]=1` (Zero flag!).
  - `SW[8:0] = 001_011_001` (`1 - 3`) → `HEX3..0 = FFFE`, `LEDR[9]=0`.
  - `SW[8:0] = 101_001_100` (`slt -4 < +1`) → `HEX3..0 = 0001`, `LEDR[9]=0`. **(Chụp hình tại đây!)**
  - `SW[8:0] = 101_100_001` (`slt +1 < -4`) → `HEX3..0 = 0000`, `LEDR[9]=1`.
  - `SW[8:0] = 010_110_011` (`3 & -2`) → `HEX3..0 = 0002`, `LEDR[9]=0`.
  - `SW[8:0] = 011_010_101` (`-3 | 2`) → `HEX3..0 = FFFF`, `LEDR[9]=0`.

### Lab 5 (`LAB5_demo.sof`) — Control Unit Decoders
- Quy ước: `SW[3:0]` chọn lệnh `0..13`. `LEDR[9:1] = {RegWrite, ImmSrc[1:0], ALUSrc, MemWrite, ResultSrc[1:0], Branch, Jump}`. `HEX3 = số lệnh`, `HEX0 = ALUControl`.
- **Các case tiêu biểu:**
  - `SW[3:0]=0000` (0: `lw`) → `LEDR[9:1] = 100100100`, `HEX3..0 = 0000`.
  - `SW[3:0]=0011` (3: `sub`) → `LEDR[9:1] = 100000000`, `HEX3..0 = 3001`.
  - `SW[3:0]=0111` (7: `beq`) → `LEDR[9:1] = 010000010`, `HEX3..0 = 7001`. **(Chụp hình tại đây!)**
  - `SW[3:0]=1100` (12: `jal`) → `LEDR[9:1] = 111001001`, `HEX3..0 = C000`.

---

## 3. Test Bộ Xử Lý RISC-V Pipeline Hoàn Chỉnh — Lab 17 (`LAB8_DE2.sof`)

### Bảng điều khiển trên kit DE2
| Thành phần | Chức năng |
|---|---|
| `KEY[0]` | **Reset** CPU, bộ đếm chu kỳ và cờ `done` |
| `KEY[1]` | **STEP** — nhấn 1 lần = chạy đúng 1 chu kỳ CPU (khi `SW[9]=0`) |
| `SW[9]` | **Run mode**: `0` = bấm tay từng chu kỳ (`KEY[1]`), `1` = chạy tự động chậm (~3 Hz) |
| `SW[8]` | `0` = xem 16 bit thấp trên `HEX3..0`, `1` = xem 16 bit cao |
| `SW[7:5]` (`sel`) | `000`: PCF \| `001`: InstrD \| `010`: ALUResultM \| `011`: `x[addr]` \| `100`: `Mem[addr×4]` \| `101`: cycles \| `110`: ResultW \| `111`: WriteDataM |
| `SW[4:0]` (`addr`) | Địa chỉ thanh ghi (`0..31`) hoặc chỉ số word bộ nhớ (`Mem[96]` → `24 = 11000`, `Mem[100]` → `25 = 11001`) |
| `HEX3..0` | 16 bit giá trị đang xem |
| `HEX4` | `{ForwardAE[1:0], ForwardBE[1:0]}` (vd: `8` = FAE=10/FBE=00, `9` = 10/01, `2` = 00/10, `4` = 01/00, `5` = 01/01) |
| `HEX5` | Giá trị `sel` (`0..7`) |
| `LEDR[0]` | `StallD` (= `StallF`) — đèn Stall |
| `LEDR[1]` | `FlushD` — đèn Flush Decode |
| `LEDR[2]` | `FlushE` — đèn Flush Execute |
| `LEDR[7]` | `cpu_clk` — nháy mỗi lần nhấn `KEY[1]` hoặc ~3 Hz khi `SW[9]=1` |
| `LEDR[8]` | `MemWriteM` — sáng khi đang ghi bộ nhớ dữ liệu (`sw`) |
| `LEDR[9]` | **`done`** — sáng cố định ngay khi `riscvtest` ghi thành công `Mem[100] = 25 (0x19)`! |

### Trình tự bấm từng bước (Step-by-Step) và các mốc chụp 3 hình Lab 17
1. **Khởi tạo:** Gạt tất cả `SW[9:0] = 0` (`SW[9]=0` STEP mode, `SW[8]=0` low half, `SW[7:5]=000` xem `PCF`).
2. **Nhấn `KEY[0]` (Reset):**
   - `HEX3..0 = 0000`, `HEX4 = 0`, `HEX5 = 0`, toàn bộ `LEDR = 0`.
3. **Nhấn `KEY[1]` 1 lần (Press 1):**
   - `HEX3..0 = 0004`. Gạt `SW[7:5]=001` (`InstrD`): `HEX3..0 = 0113` (gạt `SW[8]=1` thấy `0050` → lệnh `00500113` = `addi x2,x0,5`). Gạt lại `SW[8]=0`, `SW[7:5]=000`.
4. **Nhấn `KEY[1]` đến Press 4:** `PCF = 0010`, **`HEX4 = 8`** (`ForwardAE = 10`).
5. **Nhấn `KEY[1]` đến Press 7:** `PCF = 001C`, **`HEX4 = 9`** (`ForwardAE = 10`, `ForwardBE = 01`).
6. **MỐC CHỤP HÌNH 17(a) — Nhấn `KEY[1]` đến Press 10 (Taken Branch Flush):**
   - Kiểm tra `SW[7:5]=101` thấy `000A` (10 presses), rồi đặt lại `SW[7:5]=000`:
   - **`HEX3..0 = 0028`**, **`HEX4 = 8`** (`FAE=10`), **`LEDR[1] = 1` (`FlushD`)**, **`LEDR[2] = 1` (`FlushE`)**!
   - *(Mẹo: đổi `SW[7:5]=001` sẽ thấy `InstrD = 0293` = `addi x5,x0,0` sắp bị flush thành `00000000` ở Press 11!)*
7. **MỐC CHỤP HÌNH 17(b) — Nhấn `KEY[1]` đến Press 17 (Load-Use Stall + First Store `M[96]=7`):**
   - Kiểm tra `SW[7:5]=101` thấy `0011` (17 presses), đặt lại `SW[7:5]=000`:
   - **`HEX3..0 = 0040`**, **`LEDR[0] = 1` (`StallD`)**, **`LEDR[2] = 1` (`FlushE`)**, **`LEDR[8] = 1` (`MemWriteM`)**!
   - Nhấn thêm 1 lần (Press 18): thấy `PCF` vẫn đứng yên tại **`0040`** chứng minh pipeline đã Stall thành công!
8. **Nhấn `KEY[1]` đến Press 20 (`jal` Flush):** `PCF = 0048`, `LEDR[1] = 1` (`FlushD`), `LEDR[2] = 1` (`FlushE`).
9. **Nhấn `KEY[1]` đến Press 25 (Final Store `M[100]=25`):** `PCF = 0058`, `HEX4 = 5`, `LEDR[1]=LEDR[2]=LEDR[8]=1`.
10. **MỐC CHỤP HÌNH 17(c) — Nhấn `KEY[1]` lần thứ 26 (DONE!):**
    - **`LEDR[9]` (`done`) BẬT SÁNG!** `PCF = 0050`.
    - Kiểm tra thanh ghi (`SW[7:5] = 011`, `SW[8] = 0`):
      - `SW[4:0] = 00010` (`x2`) → **`0019`** (`25`)
      - `SW[4:0] = 00011` (`x3`) → **`0044`** (`68`)
      - `SW[4:0] = 00100` (`x4`) → **`0001`** (`1`)
      - `SW[4:0] = 00101` (`x5`) → **`000B`** (`11`)
      - `SW[4:0] = 00111` (`x7`) → **`0007`** (`7`)
      - `SW[4:0] = 01001` (`x9`) → **`0012`** (`18`)
    - Kiểm tra Data Memory (`SW[7:5] = 100`, `SW[8] = 0`):
      - `SW[4:0] = 11000` (word 24 = `Mem[96]`) → **`0007`** (`7`)
      - `SW[4:0] = 11001` (word 25 = `Mem[100]`) → **`0019`** (`25`) ← **Chụp hình tại đây với `LEDR[9]=1` đang sáng!**
11. **Kiểm tra Run Mode:** Gạt `SW[7:5]=000`, gạt **`SW[9] = 1`** → CPU tự chạy ~3 Hz trong vòng lặp cuối: `HEX3..0` tuần hoàn **`0050 → 0054 → 0058`**, `LEDR[7]` nháy ~3 Hz, `LEDR[1:2]` (Flush) nháy mỗi 3 chu kỳ, và `LEDR[9]` (`done`) giữ sáng!
