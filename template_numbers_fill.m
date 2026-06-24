%% Transformarea sabloanelor cu cifre in format FILL (pline) pt 0,6,8,9

%Caut fisierele cu cifrele dorite pt a le umple
file_exist={'0.bmp','6.bmp','8.bmp','9.bmp'}; 

figure() 
counter=0; %Pornesc numaratoarea cifrelor de la zero

for i=1:length(file_exist)
    file_name=file_exist{i};
 
    %Citesc imaginea cu cifra curenta
    img=imread(file_name);
    img_binary=logical(img); %Fac imaginea binara
    
    %Umplu golurile din cifra
    img_fill=imfill(img_binary,'holes');
    
    %Definesc cat de gros sa fie conturul cifrei
    %Cu cat aleg un nr mai mare cu atat mai ingrosata va fi cifra
    se=strel('square',3); 
    
    %Aplic ingrosarea peste cifra
    mask=imdilate(img_fill, se);
    
    %Afisez sabloanele cu cifrele ingrosate
    counter=counter+1;
    subplot(4,5,counter);
    imshow(mask);
    
    % Salvez fiecare sablon cu cifra cu denumirea:"template_fill_#.bmp"
    % Folosesc formatul standard 'bmp' pt a nu avea pierderi de pixeli
    imwrite(mask,sprintf('template_%d.bmp',counter));
end