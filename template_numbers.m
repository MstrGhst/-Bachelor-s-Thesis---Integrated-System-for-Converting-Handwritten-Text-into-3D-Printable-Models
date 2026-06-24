%% Detectarea numerelor pt template-uri de comparatie

%1 - Citire si binarizare
img=imread('Numbers.jpg'); %Citirea pozei dorite pt prelucrare
if size(img,3)==3 %Verif daca img este color 
    gray=rgb2gray(img); %Transform imaginea in grayscale
else
    gray=img; %Este deja gri sau alb negru, pastrez img initiala
end

%Transform img din grayscale in binary (0 - alb, 1 - negru)
binary=imbinarize(gray); 
binary=~binary; 

%Setez ca pragul de zgomot sa fie mai mic decat 15 pt a nu sterge
%din greseala liniile mai subtiri sau mai fine din cifre
binary=bwareaopen(binary, 15); 

%2 - Analiza obiectelor din imagine 
figure('Name','Analiza Obiectelor'); %Creez o figura pt a afisa img binary
imshow(binary); %Afisez imaginea binary 
hold on;

%3 - Extragerea cifrelor
%Extrag forma exactă a cifrei (Image) și poziția (BoundingBox) 
%pentru fiecare cifră rămasă.
properties=regionprops(binary,'BoundingBox','Image');

%Setez o dimensiune standard de 60x60 pentru toate cifrele, 
mask_size=[60,60]; 
figure('Name','Template-uri finale'); 
counter=0; %Pornesc numaratoarea cifrelor de la zero

for i=1:length(properties)
%Extrag matricea care conține doar forma exactă a cifrei curente
    number=properties(i).Image; 
    
    [h,w]=size(number); %Măsor înălțimea și lățimea cifrei

%Calculez de câte ori pot mări sau micșora cifra astfel încât să încapă 
%în lățimea și înălțimea mastii de 60x60
    scaling_factor=min((mask_size(1)-8)/h,(mask_size(2)-8)/w);
    number_rescaled=imresize(number,scaling_factor);
    
    mask=false(mask_size); %Creez o masca (matrice) de zerouri de 60x60

    %Măsor înălțimea și lățimea cifrei dupa ce a fost rescalata
    [new_h,new_w]=size(number_rescaled); 

    %Centrez cifra pe mijlocul mastii
    row=floor((mask_size(1)-new_h)/2)+1;
    col=floor((mask_size(2)-new_w)/2)+1;
    
    %Inlocuiesc pixelii negri din centrul panzei cu pixelii cifrei
    mask(row:row+new_h-1,col:col+new_w-1)=number_rescaled;
    
    %Afisez sabloanele cu cifre si incrementez nr de cifre pe care le avem
    counter=counter+1;
    subplot(4,5,counter);
    imshow(mask);

    % Salvez fiecare sablon cu cifra cu denumirea:"template_'nr'.bmp"
    % Folosesc formatul standard 'bmp' pt a nu avea pierderi de pixeli
    imwrite(mask,sprintf('template_%d.bmp',counter));
end


