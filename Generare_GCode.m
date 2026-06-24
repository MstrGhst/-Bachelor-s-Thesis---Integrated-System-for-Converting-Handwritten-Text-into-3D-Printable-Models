clc;

%Verific daca exista variabila cu textul in workspace
if ~exist('text_recunoscut', 'var')
    error('Eroare: Variabila "text_recunoscut" lipsește din Workspace. Rulați modulul OCR.');
end

%Incarc baza de date cu traiectoriile
try
    load('Baza_Date_Vectoriala.mat', 'traiectorii');
catch
    error('Eroare: Nu s-a găsit "Baza_Date_Vectoriala.mat" în folderul curent.');
end

% Parametri de aliniere a textului pe patul de printare (in mm)
spatiu_litere=10;     %Spațiul alocat unei litere + distanța până la următoarea litera
spatiu_cuvinte=12;    %Offset-ul generat de caracterul ' '
spatiu_randuri=20;    %Distanța dintre rânduri pe axa Y (in mm)
offset_X_start=20;    %Punctul de start X 
offset_Y_start=180;   %Punctul de start Y
X_maxim_admis=210;    %Lățimea maximă permisă pe X inainte de a trece la randul urmator

% Parametri de fabricație aditivă
inaltime_strat=0.2;       %Înălțimea unui strat pe Z (in mm)
numar_straturi=10;        %Grosimea totală a textului 3D (2.0 mm)
factor_extruzie=0.033;    %Multiplicatorul de volum a filamentului 
viteza_travel=18000;      %Viteza de deplasare în gol (300 mm/s)
viteza_printare=18000;    %Viteza de depunere a materialului (300 mm/s)
distanta_retractie=1.0;   %Lungimea de filament retractată (in mm)
inaltime_zhop=0.4;        %Ridicarea duzei pentru a evita coliziunile (in mm)

traseu_global_2D={}; %Matrice goala pt coord (X,Y) ale textului recunoscut
index_traseu=1;%Contor pt unde va fi salvata fiecare litera in matricea goala

offset_X_curent=offset_X_start; %Offset dinamic pe X pt fiecare litera curenta
offset_Y_currentent=offset_Y_start; %Offset dinamic pe Y pt fiecare litera curenta

%Impart textul recunoscut in cuvinte separate de ' '
cuvinte=strsplit(text_recunoscut, ' ');

%Execut urm operatii de atatea ori cateva cuvinte sunt in text
for w=1:length(cuvinte)
    cuvant=cuvinte{w}; %Extrag cuvantul curent 
    
    % Calculez cât spațiu fizic va ocupa acest cuvânt pe axa X
    lungime_estimata_cuvant=length(cuvant)*spatiu_litere;
    
    % Verific dacă cuvântul depășește marginea dreaptă a patului
    if (offset_X_curent+lungime_estimata_cuvant)>X_maxim_admis

        % Trecere pe rândul următor
        offset_X_curent=offset_X_start;
        offset_Y_currentent=offset_Y_currentent-spatiu_randuri;
    end
    
    % Generez traiectoriile pentru fiecare literă din cuvântul curent
    for i=1:length(cuvant)
        caracter=cuvant(i); %Extrag caracterul curent
        
        %Verific daca caracterul este cifra, iar daca e litera ma asigur ca
        %e de tipar
        if isstrprop(caracter, 'digit')
            nume_camp=['num', caracter]; 
        else
            nume_camp=upper(caracter);   
        end
        
        %Verific in baza de date daca exista traiectoriile pt litera
        %curenta
        if isfield(traiectorii, nume_camp)
            segmente_litera=traiectorii.(nume_camp); %Extrag traiectoriile curente pt litera
            segmente_translatate={}; %Matrice goala pt asamblarea spatiala a segmentelor 
            
            %Parcurg fiecare segment in parte
            for seg_idx=1:length(segmente_litera)
                cale_curenta=segmente_litera{seg_idx}; %Extrag coord X si Y pt fiecare segment in parte
                
                %Translatia spatiala a fiecarui pct din litera
                cale_curenta(:, 1)=cale_curenta(:, 1)+offset_X_curent;
                cale_curenta(:, 2)=cale_curenta(:, 2)+offset_Y_currentent; 
                %Memorez noile coord translatate
                segmente_translatate{seg_idx}=cale_curenta;
            end
            
            %Salvez in traseul final fiecare segment translatat
            traseu_global_2D{index_traseu}=segmente_translatate;
            index_traseu = index_traseu + 1;
            
            %Cresc cursorul pe axa X pentru următoarea literă
            offset_X_curent=offset_X_curent+spatiu_litere;
        else
            warning(['Caracterul "', caracter, '" nu există în baza de date. Va fi ignorat.']);
        end
    end
    
    % După terminarea unui cuvânt, adaug spațiu intre cuvinte
    if w<length(cuvinte)
        offset_X_curent=offset_X_curent+spatiu_cuvinte;
    end
end

%Generarea fisierului G-code
nume_fisier='Text_3D_Printabil.gcode'; %Numele cu care va fi salvat fisierul Gcode
fileID=fopen(nume_fisier, 'w'); %Deschid fisierul pt scriere

%Cazul in care nu putem deschide fisierul 
if fileID==-1
    error('Eroare: Nu s-a putut deschide fișierul G-code pentru scriere.');
end

%Parametrii de initializare a imprimantei 3D
fprintf(fileID, '; --- START GCODE CREALITY K1 ---\n');
fprintf(fileID, 'M106 S0\n');
fprintf(fileID, 'M106 P2 S0\n');
fprintf(fileID, 'START_PRINT EXTRUDER_TEMP=220 BED_TEMP=60\n');
fprintf(fileID, 'T0\n');
fprintf(fileID, 'M204 S2000\n');
fprintf(fileID, 'G1 Z3 F600\n');
fprintf(fileID, 'G92 E0\n');
fprintf(fileID, 'G90\n');
fprintf(fileID, 'G21\n');
fprintf(fileID, 'M82\n');
fprintf(fileID, 'G1 Z5.0 F3000\n\n');

extruzie_E=0; %Initializarea axei E a capului de extrudare 
offset_valoare=0.4; %Lățimea unei linii de extruziune (in mm)

inaltime_baza=3.2;  %Inălțimea suportului - 16 straturi - in mm
margine_baza=5.0;   %Spațiu liber în jurul textului (in mm)

fprintf(fileID, '; >>> CALCULARE SI PRINTARE BAZA <<<\n');

%Calculez bounding box-ul suportului de text 
min_X=inf; max_X=-inf;
min_Y=inf; max_Y=-inf;
for litera_idx=1:length(traseu_global_2D)
    for seg_idx=1:length(traseu_global_2D{litera_idx})
        pct=traseu_global_2D{litera_idx}{seg_idx};
        min_X=min(min_X, min(pct(:,1)));
        max_X=max(max_X, max(pct(:,1)));
        min_Y=min(min_Y, min(pct(:,2)));
        max_Y=max(max_Y, max(pct(:,2)));
    end
end

%Adaug distanta de siguranta de la litera pana la marginea suportului
Baza_min_X=min_X-margine_baza;
Baza_max_X=max_X+margine_baza;
Baza_min_Y=min_Y-margine_baza;
Baza_max_Y=max_Y+margine_baza;

%Calculez nr de straturi ale suportului
numar_straturi_baza=round(inaltime_baza/inaltime_strat);

%Generez fiecare strat al bazei
for strat_b=1:numar_straturi_baza
    Z_curent=strat_b*inaltime_strat;
    fprintf(fileID, '; --- STRAT BAZA %d (Z = %.2f mm) ---\n', strat_b, Z_curent);
    
    % Generez coord pe Y pentru liniile de umplere (la distanță de 0.4 mm)
    linii_Y=Baza_min_Y:offset_valoare:Baza_max_Y;
    
    %Determin cate randuri paralele sunt necesare pt a acoperi suprafata
    %bazei
    for k=1:length(linii_Y)
        Y_current=linii_Y(k);
        
        % Alternăm direcția pe axa X 
        if mod(k, 2)~= 0
            X_start=Baza_min_X; X_stop=Baza_max_X;
        else
            X_start=Baza_max_X; X_stop=Baza_min_X;
        end
        
        % Daca e prima linie de strat, capul de extrudare se muta la pct de
        % start
        if k==1
            if extruzie_E>0
                extruzie_E=extruzie_E-distanta_retractie;
                fprintf(fileID, 'G1 E%.4f F2400 ; Retractie\n', extruzie_E);
                fprintf(fileID, 'G1 Z%.3f F12000 ; Z-Hop\n', Z_curent+inaltime_zhop);
            end
            
            fprintf(fileID, 'G1 X%.3f Y%.3f F%d ; Travel start baza\n', X_start, Y_current, viteza_travel);
            fprintf(fileID, 'G1 Z%.3f F12000 ; Coborare\n', Z_curent);
            
            %Ma asigur ca duza nu scapa filament in timp ce trece pe randul
            %urmator
            if extruzie_E>0
                extruzie_E=extruzie_E+distanta_retractie;
                fprintf(fileID, 'G1 E%.4f F2400 ; Deretractie\n', extruzie_E);
            end
            
            % Extrudez prima linie
            distanta=abs(X_stop-X_start);
            extruzie_E=extruzie_E+(distanta*factor_extruzie);
            fprintf(fileID, 'G1 X%.3f Y%.3f E%.5f F%d\n', X_stop, Y_current, extruzie_E, viteza_printare);
            
        else
            %Trecerea la linia următoare
            distanta_Y=abs(Y_current-linii_Y(k-1));
            extruzie_E=extruzie_E+(distanta_Y*factor_extruzie);
            fprintf(fileID, 'G1 X%.3f Y%.3f E%.5f F%d\n', X_start, Y_current, extruzie_E, viteza_printare);
            
            %Extrudare lunga pe axa X
            distanta_X=abs(X_stop-X_start);
            extruzie_E=extruzie_E+(distanta_X*factor_extruzie);
            fprintf(fileID, 'G1 X%.3f Y%.3f E%.5f F%d\n', X_stop, Y_current, extruzie_E, viteza_printare);
        end
    end
end

fprintf(fileID, '\n; >>> PRINTARE TEXT 3D <<<\n');

%Generez fiecare strat al textului
for strat_t=1:numar_straturi
    %Ridic textul peste suport
    Z_curent=(numar_straturi_baza*inaltime_strat)+(strat_t*inaltime_strat);
    fprintf(fileID, '; --- STRAT TEXT %d (Z = %.2f mm) ---\n', strat_t, Z_curent);
    
%Parcurg fiecare literă  pentru a-i construi geometria 3D
for litera_idx=1:length(traseu_global_2D)
    segmente_litera=traseu_global_2D{litera_idx};
    poligon_litera=polyshape(); %Creez o formă geometrică goală
    fprintf(fileID, '; >>> Desenare schelet litera %d <<<\n', litera_idx);
    
    %Trec prin fiecare segment component al literei curente
    for seg_idx=1:length(segmente_litera)
        cale_segment=segmente_litera{seg_idx};
        
        %Verific dacă am presiune în duză pentru a face retracție 
        %înainte de mișcarea în gol
        if extruzie_E>0
            extruzie_E=extruzie_E-distanta_retractie;
            fprintf(fileID, 'G1 E%.4f F2400 ; Retractie\n', extruzie_E);
            fprintf(fileID, 'G1 Z%.3f F12000 ; Z-Hop\n', Z_curent+inaltime_zhop);
        end
        
        fprintf(fileID, 'G1 X%.3f Y%.3f F%d ; Travel start\n', cale_segment(1,1), cale_segment(1,2), viteza_travel);
        fprintf(fileID, 'G1 Z%.3f F12000 ; Coborare\n', Z_curent);
        
        %Verific dacă sistemul a făcut retracție anterior pentru deretracție
        if extruzie_E>0
            extruzie_E=extruzie_E+distanta_retractie;
            fprintf(fileID, 'G1 E%.4f F2400 ; Deretractie\n', extruzie_E);
        end
        
        %Calculez distanța și extrudez material punct cu punct pentru 
        %scheletul intern.
        for punct=2:size(cale_segment, 1)
            distanta=sqrt((cale_segment(punct,1)-cale_segment(punct-1,1))^2+(cale_segment(punct,2)-cale_segment(punct-1,2))^2);
            extruzie_E=extruzie_E+(distanta*factor_extruzie);
            fprintf(fileID, 'G1 X%.3f Y%.3f E%.5f F%d\n', cale_segment(punct,1), cale_segment(punct,2), extruzie_E, viteza_printare);
        end
        
        %Linia noua
        poly_seg=polybuffer(cale_segment, 'lines', offset_valoare, 'JointType', 'miter', 'MiterLimit', 2.5);
        
        %Unesc poligoanele pentru a topi intersecțiile segmentelor
        poligon_litera=union(poligon_litera, poly_seg);
    end
    
    %Desenez conturul exterior
    fprintf(fileID, '; >>> Desenare contur litera %d <<<\n', litera_idx);
    
    %Extrag coordonatele marginilor din poligonul unit
    [bound_X, bound_Y]=boundary(poligon_litera);
    
    %Delimitez golurile interioare (gaura din 'A', 'O') cu 0
    nan_idx=[0; find(isnan(bound_X)); length(bound_X)+1];
    
    %Parcurg fiecare secțiune validă a conturului exterior, izolând porțiunile separate de 0
    for n=1:length(nan_idx)-1
        start_idx=nan_idx(n)+1;
        end_idx=nan_idx(n+1)-1;
        
        %Mă asigur că secțiunea curentă a conturului conține coordonate valide
        if end_idx>=start_idx
            contur_X=bound_X(start_idx:end_idx);
            contur_Y=bound_Y(start_idx:end_idx);
            
            %Închid bucla poligonului dacă primul punct nu se suprapune perfect cu ultimul
            if contur_X(1)~=contur_X(end) || contur_Y(1)~=contur_Y(end)
                contur_X(end+1)=contur_X(1);
                contur_Y(end+1)=contur_Y(1);
            end
            
            %Aplic din nou retracția și  Z-Hop înainte de a mă deplasa spre noul perimetru
            if extruzie_E>0
                extruzie_E=extruzie_E-distanta_retractie;
                fprintf(fileID, 'G1 E%.4f F2400 ; Retractie\n', extruzie_E);
                fprintf(fileID, 'G1 Z%.3f F12000 ; Z-Hop\n', Z_curent + inaltime_zhop);
            end
            
            %Deplasare catre contur
            fprintf(fileID, 'G1 X%.3f Y%.3f F%d ; Deplasare start contur\n', contur_X(1), contur_Y(1), viteza_travel);
            fprintf(fileID, 'G1 Z%.3f F12000 ; Coborare\n', Z_curent);
            
            %Pregatesc filamentul odată ce capul de printare a ajuns la 
            %punctul de start al conturului
            if extruzie_E>0
                extruzie_E=extruzie_E+distanta_retractie;
                fprintf(fileID, 'G1 E%.4f F2400 ; Deretractie\n', extruzie_E);
            end
            
            %Parcurg punctele perimetrului calculat și extrudez materialul 
            %pentru pereții exteriori literii
            for punct=2:length(contur_X)
                distanta=sqrt((contur_X(punct)-contur_X(punct-1))^2+(contur_Y(punct)-contur_Y(punct-1))^2);
                extruzie_E=extruzie_E+(distanta*factor_extruzie);
                fprintf(fileID, 'G1 X%.3f Y%.3f E%.5f F%d\n', contur_X(punct), contur_Y(punct), extruzie_E, viteza_printare);
            end
        end
    end
end
end

%Parametrii de finalizare a imprimantei 3D
fprintf(fileID, '\n; --- END GCODE CREALITY K1 ---\n');
fprintf(fileID, 'M106 S0\n');
fprintf(fileID, 'M106 P2 S0\n');
fprintf(fileID, 'END_PRINT\n');
fprintf(fileID, 'M73 P100 R0\n');
fclose(fileID);

disp(['S-a generat fisierul G-code in: ', nume_fisier]);