library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity serializer is
    Generic ( WIDTH : natural := 16;
              DIRECTION : natural := 0); 
    Port ( load_en, shift_en, clk, reset, fall_edg_sclk : in STD_LOGIC;
           stream : out STD_LOGIC;
           data : in STD_LOGIC_VECTOR (WIDTH-1 downto 0));
end serializer;

architecture Behavioral of serializer is

signal data_inter : STD_LOGIC_VECTOR (WIDTH downto 0);
signal next_data : STD_LOGIC_VECTOR (WIDTH downto 0);

begin
    controls : process (load_en, shift_en, data_inter, data, fall_edg_sclk) begin
        if load_en = '1' then
            next_data <= data & '0';
        elsif shift_en = '0' and fall_edg_sclk = '1' then
            case DIRECTION is
                when 0 => next_data <= '0' & data_inter(WIDTH downto 1); --LSB first TAKTO TO BUDE V PROJEKTU
                when 1 => next_data <= data_inter(WIDTH-2 downto 0) & '0'; --MSB first; ted po nejakych zmenach nefunguje
                when others => next_data <= data & '0';
            end case;
        else
            next_data <= data_inter;
        end if;
    end process;
    
    shift_reg : process (clk) begin
        if rising_edge(clk) then
            if reset = '1' then
                data_inter <= (others => '0');
            else
                data_inter <= next_data;
            end if;
        end if;
    end process;
    
    mux : process (data_inter) begin
        case DIRECTION is
            when 0 => stream <= data_inter(0); -- LSB first TAKTO TO BUDE V PROJEKTU 
            when 1 => stream <= data_inter(WIDTH-1); -- MSB first
            when others => stream <= '0';
        end case;
    end process;

end Behavioral;
