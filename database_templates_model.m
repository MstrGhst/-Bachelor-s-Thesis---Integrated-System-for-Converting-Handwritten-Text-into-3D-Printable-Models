%% Crearea bazei de date cu toate template-urile
% Acelasi model folosit si pt litere mari, mici si numere

%Caut toate fisierele de tip .bmp
files=dir('*.bmp');

%mask_img contine matricele propriu-zise de 60x60 (0 si 1)
%mask_nume contine numele fisierului
mask_img=cell(1,length(files));
mask_nume=cell(1,length(files));

%Parcurg fiecare fisier gasit
for i=1:length(files)
    current_file=files(i).name;
    img=imread(current_file); %Citesc imaginea curenta
    img_binara=logical(img); %Ma asigur ca img este binara
    mask_img{i}=img_binara; %Introduc img in baza de date
    mask_nume{i}=current_file(1:end-4); %Salvez fara extensia .bmp
end

% Salvez intr-un singur fisier compact .mat
save('Baza_Date_OCR1.mat','mask_img','mask_nume');
