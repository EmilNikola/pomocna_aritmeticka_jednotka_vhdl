----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 21.10.2025 10:07:27
-- Design Name: 
-- Module Name: tb_aau - Behavioral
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

-- JE TREBA OTESTOVAT
-- SPI clocky
-- JE TREBA DOKAZAT
-- LSB first
-- JE TREBA NAPSAT
-- RNG - 1ms mezi framy, navštívené stavy FSI 
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use ieee.MATH_REAL.ALL;

entity tb_aau is

end tb_aau;

architecture Behavioral of tb_aau is
-- timing definition
constant c_CLK_per : time  := 10 ns;
-- design parameters
constant c_DATA_W : natural := 16;
shared variable seed1, seed2 : integer := 999;
shared variable inp1, inp2, flush : integer;
shared variable err_count : integer := 0;

-- generování náhodného čísla
impure function rand_int(min_val, max_val : integer) return integer is
    variable r : real;
    begin
        uniform(seed1, seed2, r);
        return integer(
            round(r * real(max_val - min_val + 1) + real(min_val) - 0.5));
end function;

-- generování náhodného vektoru v rozsahu ze nepretecem
--impure function small_rand_vec(len : integer := c_DATA_W) return std_logic_vector is
--    variable r : real;
--    variable vec : std_logic_vector(len - 1 downto 0);
--        begin
--            uniform(seed1, seed2, r);
--            if r > 0.5 then
--                vec(len-1) := '1';
--                vec(len-2 downto len-8) := "1111111";
--            else
--                vec(len-1) := '0';
--                vec(len-2 downto len-8) := "0000000";
--            end if;        
--        for i in vec'high-9 downto vec'low loop
--            uniform(seed1, seed2, r);
--            if r > 0.5 then
--                vec(i) := '1';
--            else
--                vec(i) := '0';
--            end if;
--        end loop;
--    return vec;
--end function;
-- volani funkce: small_rand_vec(len => <value>)

-- SPI IF as records
type t_SPI_MOSI is record
    SCLK : std_logic;
    CS_b : std_logic;
    MOSI : std_logic;
end record;

type t_SPI_MISO is record
    MISO : std_logic;
end record;

-- TB control signals 
signal run_clk_gen : std_logic;

-- DUT IF signals
signal clk, rst : std_logic;
signal dut_mosi : t_SPI_MOSI;
signal dut_miso : t_SPI_MISO;

-- BFM SPI MASTER
procedure send_frame(constant data_in  : in  integer;
                     variable data_out : out integer;
                     variable data2send_o : out integer;
                     
                     signal spi_mosi   : out t_SPI_MOSI;
                     signal spi_miso   : in  t_SPI_MISO;
                     c_SCLK_per : in time) is
variable data2send, data_rcv : std_logic_vector(c_DATA_W-1 downto 0);
begin
    data2send := std_logic_vector(to_signed(data_in, c_DATA_W));
    data2send_o := to_integer(signed(data2send));
    spi_mosi.cs_b <= '0';
    for idx in 0 to c_DATA_W-1 loop
        wait for c_SCLK_per/2;
        spi_mosi.sclk <= '0';
        -- Master sets output signal on SCLK falling edge
        spi_mosi.mosi <= data2send(idx);
        wait for c_SCLK_per/2;
        spi_mosi.sclk <= '1';
        -- Master samples input data on SCLK rising edge
        data_rcv(idx) := spi_miso.miso;
    end loop;
    wait for c_SCLK_per/2;
    spi_mosi.cs_b <= '1';
    data_out := to_integer(signed(data_rcv));
end procedure; 

-- prijde mi nejjednodussi udelat dalsi proceduru s dalsi promennou ktera ovlivnuje delku framu
-- send_frame_l(100, idx, fr_1, inp1, spi_mosi, spi_miso);
procedure send_frame_l(constant data_in  : in  integer;
                     constant frame_length : in integer := c_DATA_W-1;
                     variable data_out : out integer;
                     variable data2send_o : out integer;
                     
                     signal spi_mosi   : out t_SPI_MOSI;
                     signal spi_miso   : in  t_SPI_MISO;
                     c_SCLK_per : in time) is
variable data2send, data_rcv : std_logic_vector(c_DATA_W-1 downto 0);
begin
    data2send := std_logic_vector(to_signed(data_in, c_DATA_W));
    data2send_o := to_integer(signed(data2send));
    spi_mosi.cs_b <= '0';
    for idx in 0 to frame_length-1 loop
        wait for c_SCLK_per/2;
        spi_mosi.sclk <= '0';
        -- Master sets output signal on SCLK falling edge
        spi_mosi.mosi <= data2send(idx mod (c_DATA_W-1));
        wait for c_SCLK_per/2;
        spi_mosi.sclk <= '1';
        -- Master samples input data on SCLK rising edge
        data_rcv(idx mod (c_DATA_W-1)) := spi_miso.miso;
    end loop;
    wait for c_SCLK_per/2;
    spi_mosi.cs_b <= '1';
    data_out := to_integer(signed(data_rcv));
end procedure;                    

-- test procedures
procedure tc_dummy (signal spi_mosi   : out t_SPI_MOSI;
                    signal spi_miso   : in  t_SPI_MISO;
                           SPI_freq : in integer) is
    variable fr_1, fr_2 : integer;
    variable full_mult : signed(31 downto 0);
    variable exp_mult  : signed(15 downto 0);
    variable c_SCLK_per : time := time'(1.0 sec / SPI_freq);


begin
     report "-----------START-------------------------";                  
 
    -- testovani spravnosti vysledku a zaokrouhlovani pomoci RNG
    report "RNG CAST";
    for idx in 0 to 20 loop
        -- first packet
        send_frame(rand_int(min_val => -2815, max_val => 2815), fr_1, inp1, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        send_frame(rand_int(min_val => -2815, max_val => 2815), fr_2, inp2, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
             
        -- second packet
        send_frame(rand_int(min_val => -2815, max_val => 2815), fr_1, flush, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        send_frame(rand_int(min_val => -2815, max_val => 2815), fr_2, flush, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        
        report "FR1 : " & integer'image(fr_1) &
             "  FR2 : " & integer'image(fr_2);
    
        report "SOUCET : " & integer'image(inp1 + inp2);
        
        if fr_1 /= (inp1 + inp2) then
            err_count := err_count + 1;
            report "chyba souctu" severity error;
        end if; 
    
        full_mult := to_signed(inp1, 16) * to_signed(inp2, 16);    
        exp_mult := full_mult(23 downto 8);
        
        report "NASOBENI : " & integer'image(to_integer(exp_mult));

        if fr_2 /= to_integer(exp_mult) then
            err_count := err_count + 1;
            report "chyba nasobeni" severity error;
        end if;
    end loop;
    report "KONEC RNG CASTI";
    
    wait for c_SCLK_per*10;    
    
    -- testovani preteceni posilanim zamerne vysokych cisel
    report "OVERFLOW TEST";
    for idx in 0 to 4 loop
        report "DOSAZENE CISLO JE " & integer'image(20000 + idx*5000) & ", NEJPRVE ++, pak -- a nakonec -+";
        send_frame(20000 + 5000*idx, fr_1, inp1, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        send_frame(20000 + 5000*idx, fr_2, inp2, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
    
        send_frame(0, fr_1, flush, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        send_frame(0, fr_2, flush, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        report "FR1 : " & integer'image(fr_1) &
             "  FR2 : " & integer'image(fr_2);
             
        if fr_1 /= 32767 and fr_2 /= 32767 then
            err_count := err_count + 1;
            report "chyba overflow " & integer'image(fr_1) & ", " & integer'image(fr_2) severity error;
        end if;
        
        send_frame(-20000 - 5000*idx, fr_1, inp1, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        send_frame(-20000 - 5000*idx, fr_2, inp2, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
    
        send_frame(0, fr_1, flush, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        send_frame(0, fr_2, flush, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        report "FR1 : " & integer'image(fr_1) &
             "  FR2 : " & integer'image(fr_2);
  
        if fr_1 /= -32768 and fr_2 /= 32767 then
            err_count := err_count + 1;
            report "chyba overflow " & integer'image(fr_1) & ", " & integer'image(fr_2) severity error;
        end if;
        
        send_frame(-20000 - 5000*idx, fr_1, inp1, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        send_frame(20000 + 5000*idx, fr_2, inp2, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
    
        send_frame(0, fr_1, flush, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        send_frame(0, fr_2, flush, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        report "FR1 : " & integer'image(fr_1) &
             "  FR2 : " & integer'image(fr_2);

        if fr_2 /= -32768 then
            err_count := err_count + 1;
            report "chyba overflow " & integer'image(fr_1) & ", " & integer'image(fr_2) severity error;
        end if;
    end loop;     
             
    report "KONEC OVERFLOW TESTU";
    
    wait for c_SCLK_per*10;
            
    report "ZACATEK TESTU NA DELKU FRAMU";
    for idx in 5 to 25 loop
        send_frame_l(100, idx, fr_1, inp1, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        send_frame_l(100, idx, fr_2, inp2, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
    
        send_frame(0, fr_1, flush, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        send_frame(0, fr_2, flush, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        report "FR1 : " & integer'image(fr_1) &
             "  FR2 : " & integer'image(fr_2);
        report integer'image(idx);
    
        if idx /= 16 and fr_1 /= 0 and fr_2 /= 0 then
            err_count := err_count + 1;
            report "frame s chybnou delkou nebyl ignorovan" severity error;
        end if;    
    end loop;            
    report "KONEC TESTU NA DELKU FRAMU";
    
    wait for c_SCLK_per*10;
    
    report "ZACATEK TESTU NA DELKU CEKANI MEZI FRAMY";
    
    for idx in 0 to 10 loop
        send_frame(50, fr_1, inp1, spi_mosi, spi_miso, c_SCLK_per);
        wait for (0.995ms + (idx*1us));
        send_frame(100, fr_2, inp2, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        
        send_frame(0, fr_1, inp1, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        send_frame(0, fr_2, inp2, spi_mosi, spi_miso, c_SCLK_per);
        wait for c_SCLK_per*2;
        report "FR1 : " & integer'image(fr_1) &
            "  FR2 : " & integer'image(fr_2);
        report "na druhy frame se cekalo " & integer'image(995 + idx) & " us";
        
        if idx > 5 and fr_1 /= 0 and fr_2 /= 0 then
            err_count := err_count + 1;
            report "frame prijaty za vice nez 1ms byl prijat" severity error;
        end if;   
    end loop;
    
    report "KONEC TESTU NA DELKU CEKANI MEZI FRAMY";

--report "ZACATEK TESTU NA DELKU CEKANI MEZI FRAMY";

--for idx in 0 to 10 loop
--    send_frame(50, fr_1, inp1, spi_mosi, spi_miso);
--    wait for (0.5 ms + idx * 0.1 ms);
--    send_frame(100, fr_2, inp2, spi_mosi, spi_miso);
--    wait for 2 ms;

--    send_frame(0, fr_1, inp1, spi_mosi, spi_miso);
--    wait for c_SCLK_per * 2;
--    send_frame(0, fr_2, inp2, spi_mosi, spi_miso);
--    wait for c_SCLK_per * 2;

--    -- === REPORT ===
--    report "IDX = " & integer'image(idx) &
--           "  DELAY = " & time'image(0.5 ms + idx * 0.1 ms) &
--           "  FR1 = " & integer'image(fr_1) &
--           "  FR2 = " & integer'image(fr_2);

--end loop;

--report "KONEC TESTU NA DELKU CEKANI MEZI FRAMY";

    
    report "Total number of errors: " & integer'image(err_count) severity note;

    report "--------END-------------------------------------";
     
end procedure;

               
begin

-- DUT instance
i_dut : entity work.top_aau(structural)
    port map (
        clk     => clk,
        rst  => rst,
        
        SCLK    => dut_mosi.sclk,
        CS_b    => dut_mosi.cs_b,
        MOSI    => dut_mosi.mosi,
        MISO    => dut_miso.miso
    );

-- TB loopback
--dut_miso.miso <= dut_mosi.mosi;

p_clk_bfm : process begin
    if run_clk_gen = '1' then
        clk <= '0';
        wait for c_CLK_per/2;
        clk <= '1';
        wait for c_CLK_per/2;
    else 
        wait until  run_clk_gen = '1';
    end if; 
end process;

Stimuli : process 
    variable tmp : integer;
begin
    -- initial signal assignment
    dut_mosi.cs_b <= '1';
    dut_mosi.sclk <= '1';
    -- start clock generator
    run_clk_gen <= '1';
    -- reset sequence (asynchronous reset)
    rst <= '1';
    wait for 10*c_CLK_per;
    rst <= '0';
    wait for 10*c_CLK_per;

    -- Run tests --
    --send_frame(100, tmp, dut_mosi, dut_miso); 
    --report "Result is " & integer'image(tmp);
    
    for idx in 0 to 2 loop
        report "Test probiha s SCLK = " & integer'image(10000 * (10**idx)) & " Hz";
        tc_dummy(dut_mosi, dut_miso, (10000* (10**idx)));
    end loop;
    
    wait for 10*c_CLK_per;
    -- kill clock generator to stop simulation
    run_clk_gen <= '0';
    report "Simulation done" severity note;
    wait;
end process;

end Behavioral;
