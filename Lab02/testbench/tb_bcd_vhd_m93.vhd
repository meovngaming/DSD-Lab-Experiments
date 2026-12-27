-- Self-checking testbench for bcd_counter_vhd (VHDL-93 compatible for ModelSim-Altera 6.4a)
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_bcd_vhd_m93 is
end entity tb_bcd_vhd_m93;

architecture sim of tb_bcd_vhd_m93 is
  signal clk        : std_logic := '0';
  signal rst_n, clr, en : std_logic := '0';
  signal q9, q5     : std_logic_vector(3 downto 0);
  signal co9, co5   : std_logic;
  signal sim_done   : boolean := false;
begin
  clk <= not clk after 10 ns when not sim_done else '0';

  u9 : entity work.bcd_counter_vhd generic map (MAX => 9) port map (clk, rst_n, clr, en, q9, co9);
  u5 : entity work.bcd_counter_vhd generic map (MAX => 5) port map (clk, rst_n, clr, co9, q5, co5);

  process
    variable errors : integer := 0;
  begin
    wait for 25 ns; rst_n <= '1'; en <= '1';
    for i in 1 to 37 loop wait until rising_edge(clk); end loop;
    wait for 1 ns;
    if to_integer(unsigned(q5)) /= 3 or to_integer(unsigned(q9)) /= 7 then
      errors := errors + 1;
    end if;
    report "after 37 counts: " & integer'image(to_integer(unsigned(q5))) & integer'image(to_integer(unsigned(q9)));

    for i in 1 to 23 loop wait until rising_edge(clk); end loop;
    wait for 1 ns;
    if q5 /= "0000" or q9 /= "0000" then
      errors := errors + 1;
    end if;
    report "after 60 counts: " & integer'image(to_integer(unsigned(q5))) & integer'image(to_integer(unsigned(q9)));

    en <= '0';
    for i in 1 to 5 loop wait until rising_edge(clk); end loop;
    wait for 1 ns;
    if q9 /= "0000" then errors := errors + 1; end if;

    en <= '1';
    wait until rising_edge(clk);
    wait until rising_edge(clk);
    clr <= '1';
    wait until rising_edge(clk);
    wait for 1 ns;
    clr <= '0';
    if q9 /= "0000" then errors := errors + 1; end if;

    if errors = 0 then
      report "RESULT: 0 errors -> PASS";
    else
      report "RESULT: FAIL " & integer'image(errors);
    end if;
    sim_done <= true;
    wait;
  end process;
end architecture sim;
