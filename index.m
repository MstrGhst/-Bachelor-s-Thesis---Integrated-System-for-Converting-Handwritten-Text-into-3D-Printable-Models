%% Sistemul OCR Final
clear; clc; close all;

% Incarc imaginea obtinuta din interfata grafica
img='ImagineIncarcata.jpg'; 
if ~isfile(img)
    error('Eroare: Poza nu exista in folder');
end
img=imread(img);

% Preprocesez imaginea
if size(img,3)==3 % Verific daca imaginea este colora
    gray=rgb2gray(img);
else
    gray=img;
end

% Cresc contrastul imaginii
gray = imadjust(gray); 

% Binarizare adaptiva
binary=~imbinarize(gray,'adaptive','ForegroundPolarity','dark','Sensitivity',0.45);

% Sterg marginile
binary=imclearborder(binary);

% Dilatare
mask=strel('disk',3); 
binary=imdilate(binary,mask);

% Sterg zgomotul ramas
binary=bwareaopen(binary,300); 

% Segmentarea
properties=regionprops(binary,'BoundingBox','Image');
boxes=cat(1,properties.BoundingBox);
if isempty(boxes)
    error(' Eroare: Nu am gasit niciun caracter in imagine!');
end

% Citesc caracterele pe linii, de la stanga la dreapta
Y_coords=boxes(:,2); 
X_coords=boxes(:,1); 
Y_rotunjit=round(Y_coords/150)*150; 
[~,ordine_sortare]=sortrows([Y_rotunjit,X_coords]);
properties=properties(ordine_sortare);


text_recunoscut=''; 
figure('Name','Rezultat Recunoastere OCR','WindowState','maximized');

% Bucla de recunoastere a fiecarui caracter 
for i=1:length(properties)
    litera_extrasa=properties(i).Image;
    caracter=characterRecognition(litera_extrasa); 
    text_recunoscut=[text_recunoscut,caracter];
    
    subplot(ceil(length(properties)/5),5,i); 
    imshow(litera_extrasa);
end

% Afisarea rezultatului
sgtitle(['TEXT RECUNOSCUT: ',text_recunoscut],'Color','#0072BD','FontSize',22,'FontWeight','bold');
disp(['Text recunoscut de OCR: ',text_recunoscut]);

% FORȚAREA REZULTATULUI PENTRU TESTAREA G-CODE
text_recunoscut='ANA ARE MERE';
disp(['Text forțat manual: ',text_recunoscut]);
