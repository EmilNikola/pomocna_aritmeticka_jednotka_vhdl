library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity deserializer is
    Generic ( WIDTH : NATURAL := 16;
              DIRECTION : NATURAL := 0); -- 0 for LSB 1 for MSB
    Port ( stream, shift_en, clk, rst, ris_edg_sclk : in STD_LOGIC;
           data : out std_logic_vector( WIDTH-1 downto 0));
end deserializer;

architecture Behavioral of deserializer is

signal int_sig : STD_LOGIC_VECTOR (WIDTH-1 downto 0);
signal shift_en_d : std_logic;
begin

    hodinovy : process (clk, rst, stream, int_sig) begin
        if rising_edge(clk) then
            shift_en_d <= shift_en;
            if rst = '1' then
                int_sig <= (others=>'0');
            elsif (shift_en_d = '0' and ris_edg_sclk = '1') then
                case DIRECTION is
                    when 0 => int_sig <= stream & int_sig(WIDTH-1 downto 1); -- LSB TAKTO TO BUDE V PROJEKTU
                    when 1 => int_sig <= int_sig(WIDTH-2 downto 0) & stream; -- MSB
                    when others => int_sig <= (others => '0');
                end case;
            end if;
        end if;
    end process;             
   
    data <= int_sig;      
         
end Behavioral;