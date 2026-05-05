-------------------------------------------------------------------------------
-- Title      : Baseline network controller package
-- Project    : 
-------------------------------------------------------------------------------
-- File       : demo_types.vhd
-- Author     : Wojciech Zabołotny  <wzab01@gmail.com>
-- Company    : 
-- Created    : 2023-04-16
-- Last update: 2023-12-06
-- Platform   : 
-- Standard   : VHDL'93/02
-------------------------------------------------------------------------------
-- Description: 
-------------------------------------------------------------------------------
-- Copyright (c) 2023
-- License    : Dual: GPL/BSD
-------------------------------------------------------------------------------
-- Revisions  :
-- Date        Version  Author  Description
-- 2023-04-16  1.0      wzab    Created
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;               -- for type conversions


package demo_types2_pkg is

  constant NR_WIDTH2 : integer := 4;

  type DEMO_DATA2_T is record
    flag   : std_logic;
    my_data : integer;
  end record DEMO_DATA2_T;

  constant C_DEMO_DATA2_EMPTY : DEMO_DATA2_T := (flag => '0', my_data => -1);

end package demo_types2_pkg;

