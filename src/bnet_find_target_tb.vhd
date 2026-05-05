-------------------------------------------------------------------------------
-- Title      : Testbench for design "bnet_find_target"
-- Project    : 
-------------------------------------------------------------------------------
-- File       : bnet_find_target_tb.vhd
-- Author     : Wojciech Zabołotny  <wzab@wzab.nasz.dom>
-- Company    : 
-- Created    : 2023-04-16
-- Last update: 2023-04-20
-- Platform   : 
-- Standard   : VHDL'93/02
-------------------------------------------------------------------------------
-- Description: 
-------------------------------------------------------------------------------
-- Copyright (c) 2023 
-------------------------------------------------------------------------------
-- Revisions  :
-- Date        Version  Author  Description
-- 2023-04-16  1.0      wzab	Created
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;               -- for type conversions
library std;
use std.env.finish;

library work;
use work.bnet_pkg.all;


-------------------------------------------------------------------------------

entity bnet_find_target_tb is

end entity bnet_find_target_tb;

-------------------------------------------------------------------------------

architecture tst of bnet_find_target_tb is

  -- component ports
  signal occupancy : unsigned(NR_WIDTH-1 downto 0) := (others => '0');
  signal valid     : std_logic_vector((2**NR_WIDTH)-1 downto 0) := (others => '0');
  signal out_valid : std_logic_vector((2**NR_WIDTH)-1 downto 0);
  signal aux_valid : std_logic_vector((2**NR_WIDTH)-1 downto 0);
  signal targets   : bnet_target_arr_t;
  signal switch_sel : bnet_switch_sel_t :=(others =>  (others => '-'));

  -- clock
  signal Clk : std_logic := '1';

begin  -- architecture tst

  -- component instantiation
  DUT: entity work.bnet_find_target
    port map (
      occupancy => occupancy,
      valid     => valid,
      out_valid => out_valid,
      aux_valid => aux_valid,
      targets   => targets,
      clk       => clk);
  
  bnet_set_switch_1: entity work.bnet_set_switch
    port map (
      targets    => targets,
      switch_sel => switch_sel,
      clk        => clk);
  
  -- clock generation
  Clk <= not Clk after 10 ns;

  -- waveform generation
  WaveGen_Proc: process
  begin
    -- insert signal assignments here
    wait until Clk = '1';
  end process WaveGen_Proc;

  r1: process (clk)
    variable sstop : boolean;
  begin
    if(rising_edge(clk)) then
      occupancy <= occupancy + 1;
      if occupancy = (2**NR_WIDTH)-1 then
        occupancy <= (others => '0');
        valid <= std_logic_vector(unsigned(valid)+1);
        sstop := true;
        for i in 0 to (2**NR_WIDTH)-1 loop
          if valid(i) = '0' then
            sstop := false;
          end if;
        end loop;  -- i
      end if;
      if sstop then
        finish;
      end if;
    end if;    
  end process r1;                       
end architecture tst;

-------------------------------------------------------------------------------

configuration bnet_find_target_tb_tst_cfg of bnet_find_target_tb is
  for tst
  end for;
end bnet_find_target_tb_tst_cfg;

-------------------------------------------------------------------------------
