-- ============================================================================
--  DSD Lab 3 - Experiment 2 (VHDL Testbench for seq1011_moore_vhd)
--  Student : Tran Huynh Trong Dai - EEEEIU22009
--  Verifies the exact 11-bit overlapping sequence 10110111011 from Lab 3 manual
-- ============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_seq1011_vhd is
end entity tb_seq1011_vhd;

architecture sim of tb_seq1011_vhd is
  signal clk   : std_logic := '0';
  signal rst_n : std_logic := '0';
  signal en    : std_logic := '0';
  signal x     : std_logic := '0';
  signal z     : std_logic;
  signal state : std_logic_vector(2 downto 0);
  signal done  : boolean := false;
begin
  clk <= not clk after 10 ns when not done else '0';

  dut : entity work.seq1011_moore_vhd
    port map (
      clk   => clk,
      rst_n => rst_n,
      en    => en,
      x     => x,
      z     => z,
      state => state
    );

  process
    constant STREAM : std_logic_vector(0 to 10) := "10110111011";
    type int_arr is array (0 to 10) of integer;
    constant EXP_ST : int_arr := (1, 2, 3, 4, 2, 3, 4, 1, 2, 3, 4);
    constant EXP_Z  : std_logic_vector(0 to 10) := "00010010001";
    variable errs   : integer := 0;
    variable hits   : integer := 0;
  begin
    rst_n <= '0'; en <= '0'; x <= '0';
    wait for 35 ns;
    rst_n <= '1';
    wait until falling_edge(clk);

    for i in 0 to 10 loop
      x  <= STREAM(i);
      en <= '1';
      wait until rising_edge(clk);
      wait for 2 ns;
      en <= '0';
      if z = '1' then
        hits := hits + 1;
      end if;
      if (to_integer(unsigned(state)) /= EXP_ST(i)) or (z /= EXP_Z(i)) then
        report "FAIL bit " & integer'image(i+1) &
               " state=" & integer'image(to_integer(unsigned(state))) &
               " exp=" & integer'image(EXP_ST(i)) &
               " z=" & std_logic'image(z) severity error;
        errs := errs + 1;
      end if;
      wait until falling_edge(clk);
    end loop;

    if errs = 0 and hits = 3 then
      report "PASS: seq1011_moore_vhd matched all 11 steps with 3 overlapping detections (Tran Huynh Trong Dai - EEEEIU22009)" severity note;
    else
      report "FAIL: seq1011_moore_vhd errors=" & integer'image(errs) & " hits=" & integer'image(hits) severity failure;
    end if;

    done <= true;
    wait;
  end process;
end architecture sim;
