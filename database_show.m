%% Vizualizarea bazei de date complete

load('Baza_Date_OCR.mat'); %Incarc baza de date
contor=length(mask_nume); %Aflu cate sabloane am in total
figure();

%Pt un numar de 87 de sabloane vom avea:
columns=10; %10 coloane
rows=ceil(contor/columns); %9 randuri

%Afisez fiecare sablon
for i=1:contor
    subplot(rows,columns,i);
    imshow(mask_img{i}); % Afisez imaginea sablonului
    
    % Pun ca titlu indexul si numele pozei
    % Interpreter 'none' asigura ca numele precum 'fill_A' nu da eroare
    titlu=sprintf('%d: %s', i, mask_nume{i});
    title(titlu, 'Interpreter', 'none', 'FontSize', 8, 'Color', '#D95319', 'FontWeight', 'bold');
end