----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 24.09.2025 12:19:14
-- Design Name: 
-- Module Name: testbench_klopny_obvod - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity tb_for_combined is
-- empty
end tb_for_combined;

architecture testbench of tb_for_combined is

constant c_CLK_PER : time := 10ns;
constant SCLK_PER : time := 0.1us;

constant WIDTH : natural := 16;
constant DIRECTION : natural := 0; -- 0 for LSB

constant TARGET_TIME : time := 1ms;

-----------------------------------------------

signal CS_b, SCLK, MISO, MOSI : STD_LOGIC;
signal clk, rst : std_logic;

begin
-- instance of component
i_dut : entity work.top_aau(Structural)
    port map (
        clk  => clk,
        rst  => rst,
        
        SCLK    => SCLK,
        CS_b    => CS_b,
        MOSI    => MOSI,
        MISO    => MISO
    );

--clock generator
clk_gen : process
    begin
        clk <= '0';
        wait for c_CLK_PER/2;
        clk <= '1';
        wait for c_CLK_PER/2;
    end process;

sclk_gen : process
    begin
        SCLK <= '0';
        wait for SCLK_PER/2;
        SCLK <= '1';
        wait for SCLK_PER/2;
    end process;
    
whatevs_data_gen : process
    begin
        MOSI <= '1';
        wait for SCLK_PER/3;
        MOSI <= '0';
        wait for SCLK_PER/3;
                MOSI <= '0';
        wait for SCLK_PER/3;
                MOSI <= '0';
        wait for SCLK_PER/3;
                MOSI <= '0';
        wait for SCLK_PER/3;
                MOSI <= '0';
        wait for SCLK_PER/3;
                MOSI <= '0';
        wait for SCLK_PER/3;
    end process;
   
--stimuli process
stimuli : process begin
    -- CS_b, MOSI, load_data a data_in ???,
    
    CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;

    
--    wait;
end process;

end testbench;

