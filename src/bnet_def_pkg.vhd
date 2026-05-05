-------------------------------------------------------------------------------
-- Title      : Baseline network controller package
-- Project    : 
-------------------------------------------------------------------------------
-- File       : bnet_def_pkg.vhd
-- Author     : Wojciech Zabołotny  <wzab01@gmail.com>
-- Company    : 
-- Created    : 2023-04-16
-- Last update: 2023-12-05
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


package bnet_def_pkg is

constant NR_WIDTH : integer := 5;
constant REGISTERED : std_logic_vector(NR_WIDTH-1 downto 0) :=  "00000";
subtype BNET_PAYLOAD_T is integer;
constant C_PAYLOAD_EMPTY : BNET_PAYLOAD_T := -1;

end package bnet_def_pkg;