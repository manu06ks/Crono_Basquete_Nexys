library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;

entity cronometro is
generic ( clock_FREQ : integer := 50_000_000 );
port( 
	entrada    : in STD_LOGIC_VECTOR(7 downto 0);
	cron_clock : in STD_LOGIC;
	ucf_para_continua : in STD_LOGIC;
	cron_reset : in STD_LOGIC;
	ucf_carga : in STD_LOGIC;
	ucf_SW_QT  : IN  STD_LOGIC_VECTOR (1 downto 0);
    ucf_SW_MIN : IN  STD_LOGIC_VECTOR (3 downto 0);
    ucf_SW_SEG : IN  STD_LOGIC_VECTOR (1 downto 0);
	cron_stop  : out STD_LOGIC;
	min_saida  : out integer range 99 DOWNTO 0;
	seg_saida  : out integer range 59 DOWNTO 0
);
end cronometro;

architecture cronometro of cronometro is
	type states is (IDLE, COUNTING, STOPPED, MODE_SET); 
	signal clock_cent : STD_LOGIC;
	signal contador  : INTEGER range 0 to clock_FREQ := 0;
	signal centesimos   : INTEGER RANGE 99 DOWNTO 0;	
	signal segundos  : INTEGER RANGE 59 DOWNTO 0;
	signal minutos   : INTEGER RANGE 12 DOWNTO 0;
	signal quarto    : INTEGER RANGE 3 DOWNTO 0;
	signal nst, pst  : states; --presentstate
begin

divisor : 
	process(cron_clock)
	begin
		if rising_edge(cron_clock) then
			if contador = ((clock_FREQ - 1) / 100) then
				clock_cent <= '1';
				contador <= 0;
			else
				contador <= contador + 1;
				clock_cent <= '0';
			 end if;
		end if;
	end process;
			
estado: 
	process(cron_clock)
	begin
		if rising_edge(cron_clock) then
			case pst is	--state machine
				when IDLE => 
					if ucf_carga = '1' then
						-- checar se registradores são setados mesmo no idle
						minutos <= conv_integer(ucf_SW_MIN);
						segundos <= conv_integer(ucf_SW_SEG);
						quarto <= conv_integer(ucf_SW_QT); --setar quarto (checar se é assim)
						centesimos <= 0;
						cron_stop <= '0';
						pst <= nst;
					end if;
				when MODE_SET =>
					if ucf_para_continua = '1' then
						pst <= COUNTING;
					else
						pst <= STOPPED;
					end if; 
					--FAZER FLAG DE NBA / FIBA		
					--pensar em + de um botão para setar o quarto 	
				when STOPPED =>
					if ucf_para_continua = '1' then
						pst <= COUNTING;
					end if;
				when COUNTING =>
				--pst <= nst;
			end case;
			end if;
	end process;
	
decrementador : 
	process(clock_cent, cron_reset)
	begin
		if cron_reset = '1' then --config reset asincrono
				segundos <= 0;
				centesimos <= 0;
				cron_stop <= '0';
				nst <= idle;
		else
			if rising_edge(clock_cent) then	
				if pst = COUNTING then
					if minutos = 0 and segundos = 0 and centesimos = 0 then
						cron_stop <= '1';
						nst <= IDLE;
					else
						if centesimos = 0 then
							centesimos <= 99;
							segundos <= segundos - 1;
						else 
							centesimos <= centesimos - 1;
						end if;
						if segundos = 0 then
							segundos <= 59;
							minutos <= minutos - 1;
						end if;
					end if;
				end if;
			end if;
		end if;
	end process;
	

	min_saida <= minutos;
	seg_saida <= segundos;

end cronometro;

