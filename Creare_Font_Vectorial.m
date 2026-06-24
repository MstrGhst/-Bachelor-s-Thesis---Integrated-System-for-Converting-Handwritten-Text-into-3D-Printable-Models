% Baza de date cu traiectoriile geometrice (X, Y) 
% pentru caracterele alfanumerice (Multi-Stroke)

% Inițializarea structurii principale
traiectorii = struct();

% Definirea alfabetului (A-Z)
% Utilizez "cell arrays" ({}) pentru a stoca segmente independente
traiectorii.A={[0 0; 4 10; 8 0], [2 5; 6 5]}; 
traiectorii.B={[0 0; 0 10; 6 10; 8 8; 6 5; 0 5], [6 5; 8 2; 6 0; 0 0]};
traiectorii.C={[8 8; 6 10; 2 10; 0 8; 0 2; 2 0; 6 0; 8 2]};
traiectorii.D={[0 0; 0 10; 5 10; 8 7; 8 3; 5 0; 0 0]};
traiectorii.E={[8 0; 0 0; 0 10; 8 10], [0 5; 6 5]};
traiectorii.F={[0 0; 0 10; 8 10], [0 5; 6 5]};
traiectorii.G={[8 8; 6 10; 2 10; 0 8; 0 2; 2 0; 6 0; 8 2; 8 5; 4 5]};
traiectorii.H={[0 0; 0 10], [8 0; 8 10], [0 5; 8 5]}; 
traiectorii.I={[0 0; 8 0], [4 0; 4 10], [0 10; 8 10]};
traiectorii.J={[0 4; 0 2; 2 0; 6 0; 8 2; 8 10]};
traiectorii.K={[0 0; 0 10], [8 10; 0 5; 8 0]};
traiectorii.L={[0 10; 0 0; 8 0]};
traiectorii.M={[0 0; 0 10; 4 5; 8 10; 8 0]};
traiectorii.N={[0 0; 0 10; 8 0; 8 10]};
traiectorii.O={[2 0; 0 2; 0 8; 2 10; 6 10; 8 8; 8 2; 6 0; 2 0]};
traiectorii.P={[0 0; 0 10; 6 10; 8 8; 8 7; 6 5; 0 5]};
traiectorii.Q={[2 0; 0 2; 0 8; 2 10; 6 10; 8 8; 8 2; 6 0; 2 0], [6 4; 8 0]};
traiectorii.R={[0 0; 0 10; 6 10; 8 8; 8 7; 6 5; 0 5], [4 5; 8 0]};
traiectorii.S={[8 8; 6 10; 2 10; 0 8; 0 6; 2 5; 6 5; 8 4; 8 2; 6 0; 2 0; 0 2]};
traiectorii.T={[4 0; 4 10], [0 10; 8 10]};
traiectorii.U={[0 10; 0 2; 2 0; 6 0; 8 2; 8 10]};
traiectorii.V={[0 10; 4 0; 8 10]};
traiectorii.W={[0 10; 2 0; 4 5; 6 0; 8 10]};
traiectorii.X={[0 10; 8 0], [0 0; 8 10]}; 
traiectorii.Y={[0 10; 4 5], [8 10; 4 5], [4 5; 4 0]};
traiectorii.Z={[0 10; 8 10; 0 0; 8 0]};

% Definirea cifrelor (0-9)
traiectorii.num0={[3 0; 1 2; 1 8; 3 10; 5 10; 7 8; 7 2; 5 0; 3 0]}; 
traiectorii.num1={[0 8; 4 10; 4 0], [0 0; 8 0]};
traiectorii.num2={[0 8; 2 10; 6 10; 8 8; 0 0; 8 0]};
traiectorii.num3={[0 8; 2 10; 6 10; 8 8; 4 5], [4 5; 8 2; 6 0; 2 0; 0 2]};
traiectorii.num4={[6 0; 6 10], [6 10; 0 4; 8 4]};
traiectorii.num5={[8 10; 0 10; 0 5; 6 5; 8 3; 6 0; 0 0; 0 2]};
traiectorii.num6={[8 8; 6 10; 2 10; 0 8; 0 2; 2 0; 6 0; 8 2; 8 4; 6 5; 0 5]};
traiectorii.num7={[0 10; 8 10; 2 0], [2 5; 6 5]};
traiectorii.num8={[4 5; 0 7; 0 9; 2 10; 6 10; 8 9; 8 7; 4 5; 0 3; 0 1; 2 0; 6 0; 8 1; 8 3; 4 5]};
traiectorii.num9={[8 5; 2 5; 0 7; 0 8; 2 10; 6 10; 8 8; 8 2; 6 0; 2 0; 0 2]};

% Salvarea bazei de date 
nume_fisier='Baza_Date_Vectoriala.mat';
save(nume_fisier,'traiectorii');
disp(['Succes! Baza de date a fost salvată ca: ',nume_fisier]);

% Vizualizarea traiectoriile generate 
caractere=fieldnames(traiectorii);%Salvez intr-o lista etichetele campurilor structurii
numar_caractere=length(caractere);%Calculez câte elemente am în total în listă

%Calculez de câte randuri am nevoie pt 9 coloane
figure('Color', 'w');
coloane=9;
randuri=ceil(numar_caractere/coloane); 

%Parcurg fiecare caracter
for i=1:numar_caractere
    nume_camp=caractere{i}; %Extrag numele caracterului curent
    segmente=traiectorii.(nume_camp);%Extrag toată matricea acelui caracter din structura 
    
    %Fiecare caracter il afisez intr-un subplot separat
    subplot(randuri,coloane,i);
    hold on;
    
    % Parcurg fiecare segment individual al caracterului curent
    for seg_idx=1:length(segmente)
        matrice_puncte=segmente{seg_idx};%Extrag matricea de coordonate doar pentru linia curentă
        plot(matrice_puncte(:,1), matrice_puncte(:,2), '-k', 'LineWidth', 2);
        plot(matrice_puncte(:,1), matrice_puncte(:,2), 'or', 'MarkerSize', 3, 'MarkerFaceColor', 'r');
    end
    
    %Largesc putin bounding box-ul pt estetic
    xlim([-1 9]);
    ylim([-1 11]);
    axis equal;
    axis off; 
    
    titlu_litera=strrep(nume_camp, 'num', ''); %Inlocuiesc "num" cu cifra curenta
    title(titlu_litera, 'FontSize', 12, 'FontWeight', 'bold');
end