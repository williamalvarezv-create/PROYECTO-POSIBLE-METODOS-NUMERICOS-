%% =====================================================================
%% MONITOR DE MÉTODOS NUMÉRICOS - COMPATIBLE CON VERSIONES ANTERIORES
%% =====================================================================
clear; clc; close all;

puertoCOM = 'COM3'; % <-- Tu puerto detectado
baudios = 9600;

% INSTANCIACIÓN CLÁSICA (Compatible con tu versión de MATLAB)
% Si había un puerto abierto por error, lo cerramos primero para evitar bloqueos
puertosAbiertos = instrfind('Port', puertoCOM);
if ~isempty(puertosAbiertos)
    fclose(puertosAbiertos);
    delete(puertosAbiertos);
end

% Creamos y configuramos el objeto serial clásico
arduino = serial(puertoCOM, 'BaudRate', baudios);
fopen(arduino); % Abrimos el canal de comunicación

% Parámetros de la interfaz gráfica
puntosMaximos = 30; 
tiempo = [];
temperatura = [];
derivadas = [];

% Crear ventana de gráficos
figure('Name', 'Proyecto Métodos Numéricos - DHT11', 'NumberTitle', 'off');

% Gráfica 1: Mínimos Cuadrados
subplot(2,1,1);
graficaDatos = plot(NaN, NaN, 'ko', 'MarkerFaceColor', 'b', 'MarkerSize', 6); hold on;
graficaRegresion = plot(NaN, NaN, '-r', 'LineWidth', 2);
title('Ajuste de Curvas en Tiempo Real (Mínimos Cuadrados Grado 2)');
ylabel('Temperatura (°C)');
legend('Datos Sensor', 'Modelo Polinomial', 'Location', 'northwest');
grid on;

% Gráfica 2: Diferenciación Numérica
subplot(2,1,2);
graficaDerivada = plot(NaN, NaN, '-g', 'LineWidth', 2);
title('Velocidad del Cambio Térmico (Diferencias Finitas)');
xlabel('Número de Muestra');
ylabel('Razón de Cambio (°C/s)');
grid on;

disp('Conectado con éxito. Recolectando datos numéricos...');
contador = 1;

%% BUCLE PRINCIPAL DE PROCESAMIENTO
while ishandle(graficaDatos)
    % Verificar si hay datos esperando en el buffer
    if arduino.BytesAvailable > 0
        % Leer la línea enviada por Arduino
        lineaDatos = fgetl(arduino);
        datosNumericos = str2num(lineaDatos); 
        
        if length(datosNumericos) == 2
            tempActual = datosNumericos(1);
            
            tiempo(contador) = contador;
            temperatura(contador) = tempActual;
            
            %% === MÉTODO NUMÉRICO 1: REGRESIÓN (MÍNIMOS CUADRADOS) ===
            if contador >= 3
                coeficientes = polyfit(tiempo, temperatura, 2); 
                curvaAjustada = polyval(coeficientes, tiempo);
                set(graficaRegresion, 'XData', tiempo, 'YData', curvaAjustada);
            end
            
            %% === MÉTODO NUMÉRICO 2: DIFERENCIACIÓN NUMÉRICA ===
            if contador >= 2
                h = 2; % Paso de tiempo (2 segundos)
                derivadaActual = (temperatura(end) - temperatura(end-1)) / h;
                derivadas(contador) = derivadaActual;
            else
                derivadas(contador) = 0;
            end
            
            %% === ACTUALIZACIÓN DE LÍMITES (VENTANA MÓVIL) ===
            if contador > puntosMaximos
                limiteInferior = contador - puntosMaximos;
            else
                limiteInferior = 1;
            end
            
            % Refrescar Gráfica 1
            set(graficaDatos, 'XData', tiempo, 'YData', temperatura);
            subplot(2,1,1); xlim([limiteInferior, contador+1]);
            
            % Refrescar Gráfica 2
            set(graficaDerivada, 'XData', tiempo, 'YData', derivadas);
            subplot(2,1,2); xlim([limiteInferior, contador+1]);
            
            drawnow; 
            contador = contador + 1;
        end
    end
    pause(0.1); % Pausa de seguridad para estabilidad
end

%% CIERRE SEGURO DEL PUERTO
fclose(arduino);
delete(arduino);
clear arduino;
disp('Puerto serial cerrado de forma segura.');