%% Detectarea literelor mici (de mana) pt template-uri de comparatie

%1 - Citire si binarizare
img=imread('Small_Letters.jpeg'); %Citirea pozei dorite pt prelucrare
if size(img,3)==3 %Verif daca img este color 
    gray=rgb2gray(img); %Transform imaginea in grayscale
else
    gray=img; %Este deja gri sau alb negru, pastrez img initiala
end

%Transform img din grayscale in binary (0 - alb, 1 - negru)
binary=imbinarize(gray); 
binary=~binary; 

%Setez ca pragul de zgomot sa fie mai mic decat 15 pt a nu sterge
%din greseala liniile mai subtiri sau mai fine din litere
binary=bwareaopen(binary, 15); 

%2 - Analiza obiectelor din imagine 
figure('Name','Analiza Obiectelor'); %Creez o figura pt a afisa img binary
imshow(binary); %Afisez imaginea binary 
hold on;

%3 - Extragerea literelor
%Extrag forma exactă a literei (Image) și poziția (BoundingBox) 
%pentru fiecare literă rămasă.
properties=regionprops(binary,'BoundingBox','Image');

%Setez o dimensiune standard de 60x60 pentru toate literele, 
mask_size=[60,60]; 
figure('Name','Template-uri finale'); 
counter=0; %Pornesc numaratoarea literelor de la zero

all_objects=length(properties);% Extrag toate obiectele gasite

% Calculez cate randuri si coloane imi trebuie pt subplot in functie de 
%nr total de obiecte gasite
col3=7;
row3=ceil(all_objects/col3);

for i=1:all_objects
%Extrag matricea care conține doar forma exactă a literei curente
    letter2=properties(i).Image; 
    
    [h,w]=size(letter2); %Măsor înălțimea și lățimea literei

%Calculez de câte ori pot mări sau micșora litera astfel încât să încapă 
%în lățimea și înălțimea mastii de 60x60
    scaling_factor=min((mask_size(1)-8)/h,(mask_size(2)-8)/w);
    number_rescaled=imresize(letter2,scaling_factor);
    
    mask=false(mask_size); %Creez o masca (matrice) de zerouri de 60x60

    %Măsor înălțimea și lățimea literei dupa ce a fost rescalata
    [new_h,new_w]=size(number_rescaled);

    %Centrez litera pe mijlocul mastii
    row=floor((mask_size(1)-new_h)/2)+1;
    col=floor((mask_size(2)-new_w)/2)+1;
    
    %Inlocuiesc pixelii negri din centrul panzei cu pixelii literei
    mask(row:row+new_h-1,col:col+new_w-1)=number_rescaled;
    
    %Afisez sabloanele si incrementez nr de obiecte extrase
    counter=counter+1;
    subplot(row3,col3,counter);
    imshow(mask);
    
    % Salvez fiecare sablon cu litera cu denumirea:"template_#.bmp"
    % Folosesc formatul standard 'bmp' pt a nu avea pierderi de pixeli
    imwrite(mask, sprintf('template_%d.bmp', counter));
end