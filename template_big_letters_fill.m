%% Transformarea sabloanelor cu litere in format FILL (pline) pt A,B,D,O,P,Q,R

%Caut fisierele cu literele dorite pt a le umple
file_exist={'A.bmp','B.bmp','D.bmp','O.bmp','P.bmp','Q.bmp','R.bmp'}; 

figure(); 
counter=0; %Pornesc numaratoarea literelor de la zero

for i=1:length(file_exist)
    file_name=file_exist{i};
    
    %Citesc imaginea cu litera curenta
    img=imread(file_name);
    img_binary=logical(img); %Fac imaginea binara
    
    %Umplu golurile din litera
    img_fill=imfill(img_binary,'holes');
    
    %Definesc cat de gros sa fie conturul literei
    %Cu cat aleg un nr mai mare cu atat mai ingrosata va fi litera
    se=strel('square',3); 
    
    %Aplic ingrosarea peste cifra
    mask=imdilate(img_fill,se);

    %Afisez sabloanele cu cifrele ingrosate
    counter=counter+1;
    subplot(4,5,counter);
    imshow(mask);
    
   % Salvez fiecare sablon cu cifra cu denumirea:"template_fill_#.bmp"
    % Folosesc formatul standard 'bmp' pt a nu avea pierderi de pixeli
    imwrite(mask,sprintf('template_%c.bmp',counter));
end
