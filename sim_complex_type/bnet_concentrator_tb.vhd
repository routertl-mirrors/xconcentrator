-------------------------------------------------------------------------------
-- Title      : Testbench for design "bnet_concentrator"
-- Project    : 
-------------------------------------------------------------------------------
-- File       : bnet_concentrator_tb.vhd
-- Author     : Wojciech Zabołotny  <wzab01@gmail.com>
-- Company    : 
-- Created    : 2023-05-02
-- Last update: 2023-12-06
-- Platform   : 
-- Standard   : VHDL'93/02
-------------------------------------------------------------------------------
-- Description: 
-------------------------------------------------------------------------------
-- Copyright (c) 2023 
-------------------------------------------------------------------------------
-- Revisions  :
-- Date        Version  Author  Description
-- 2023-05-02  1.0      wzab    Created
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;
use ieee.math_real.all;
library lib1;
use lib1.bnet_pkg.all;
library lib2;
use lib2.bnet_pkg.all;
library work;
use work.wz_random_pkg.all;
-------------------------------------------------------------------------------

entity bnet_concentrator_tb is

end entity bnet_concentrator_tb;

-------------------------------------------------------------------------------

architecture sim of bnet_concentrator_tb is

  constant NR_WIDTH : integer := 4;
  -- Probability of presence of data on the input
  constant prob : real := 0.8;
  constant thresh : unsigned(15 downto 0) := to_unsigned(integer(prob*real(2**16)),16);
  -- Output files
  file fout1 : text open write_mode is "output1.txt";
  file fout2 : text open write_mode is "output2.txt";

  -- component ports
  signal data1_i : lib1.bnet_pkg.BNET_INPUT_ARR_T(lib1.bnet_pkg.C_BNET_NINPUTS-1 downto 0);
  signal data2_i : lib2.bnet_pkg.BNET_INPUT_ARR_T(lib2.bnet_pkg.C_BNET_NINPUTS-1 downto 0);
  signal dav1_o, dav2_o  : std_logic;
  signal data1_o : lib1.bnet_pkg.BNET_OUTPUT_ARR_T(lib1.bnet_pkg.C_BNET_NINPUTS-1 downto 0);
  signal data2_o : lib2.bnet_pkg.BNET_OUTPUT_ARR_T(lib2.bnet_pkg.C_BNET_NINPUTS-1 downto 0);
  signal rst_p  : std_logic := '1';

  -- clock
  signal clk : std_logic := '1';

begin  -- architecture sim

  -- process generating the simulation conditions
  process (clk, rst_p) is
    variable v_first   : unsigned(NR_WIDTH-1 downto 0);
    variable v_current : unsigned(31 downto 0);
    variable v_active  : unsigned(lib1.bnet_pkg.C_BNET_NINPUTS-1 downto 0);

  begin  -- process
    if rst_p = '1' then                 -- asynchronous reset (active low)
      data1_i    <= lib1.bnet_pkg.C_BNET_INPUTS_EMPTY;
      data2_i    <= lib2.bnet_pkg.C_BNET_INPUTS_EMPTY;
      v_current := (others => '0');
    elsif clk'event and clk = '1' then  -- rising clock edge
      -- Create the list of active inputs
      for i in 0 to 2**NR_WIDTH-1 loop
        if random_unsigned(16) < thresh then
          v_active(i) := '1';
        else
          v_active(i) := '0';
        end if;
      end loop;  -- i
      -- Generate the input values:
      data1_i   <= lib1.bnet_pkg.C_BNET_INPUTS_EMPTY;
      data2_i   <= lib2.bnet_pkg.C_BNET_INPUTS_EMPTY;
      --v_current := v_first;
      for i in 0 to 2**NR_WIDTH-1 loop
        if v_active(i) = '1' then
          data1_i(i).valid   <= '1';
          data2_i(i).valid   <= '1';         
          data2_i(i).payload <= (my_data => to_integer(v_current), flag => '1');
          data1_i(i).payload <= to_integer(v_current);
          v_current         := v_current + 1;
        end if;
      end loop;  -- i
    end if;
  end process;

  -- component instantiation
  DUT1 : entity lib1.bnet_concentrator
    port map (
      data_i => data1_i,
      dav_o  => dav1_o,
      data_o => data1_o,
      clk    => clk,
      rst_p  => rst_p);

  DUT2 : entity lib2.bnet_concentrator
    port map (
      data_i => data2_i,
      dav_o  => dav2_o,
      data_o => data2_o,
      clk    => clk,
      rst_p  => rst_p);

  -- Print results to the output file
  pr1 : process (clk) is
    variable ln : line;
  begin  -- process pr1
    if clk'event and clk = '1' then     -- rising clock edge
      if dav1_o = '1' then
        for i in 0 to 2**NR_WIDTH-1 loop
          write(ln, data1_o(i));
          writeline(fout1, ln);
        end loop;  -- i
      end if;
    end if;
  end process pr1;
  
  -- Print results to the output file
  pr2 : process (clk) is
    variable ln : line;
  begin  -- process pr2
    if clk'event and clk = '1' then     -- rising clock edge
      if dav2_o = '1' then
        for i in 0 to 2**NR_WIDTH-1 loop
          write(ln, data2_o(i).my_data);
          writeline(fout2, ln);
        end loop;  -- i
      end if;
    end if;
  end process pr2;
  -- clock generation
  Clk <= not Clk after 10 ns;

  -- waveform generation
  WaveGen_Proc : process
  begin
    -- insert signal assignments here
    wait until Clk = '1';
    wait for 30 ns;
    rst_p <= '0';
  end process WaveGen_Proc;
end architecture sim;

-------------------------------------------------------------------------------

configuration bnet_concentrator_tb_sim_cfg of bnet_concentrator_tb is
  for sim
  end for;
end bnet_concentrator_tb_sim_cfg;

-------------------------------------------------------------------------------
