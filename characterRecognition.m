function character=characterRecognition(snap)
% Functia primeste o imagina binara a unui sablon din baza de date (snap) 
% si returneaza caracterul corespunzator bazat pe corelatie 2D

load('Baza_Date_OCR.mat'); %Incarc baza de date in memorie
snap=imresize(snap, [60 60]); %Scalez imaginea de test la 60x60

% Bucla de corelație (template matching)
comp=[]; % vector pt compararea sabloanelor
for i=1:length(mask_img)
    % Calculez corelația 2D între imaginea de test ('snap') și șablonul
    % curent 'mask_img{i}'
    sem=corr2(mask_img{i}, snap); 
    comp=[comp sem]; 
end

vd=find(comp==max(comp)); %Extrag indexul cel mai potrivit
vd=vd(1); %În caz de egalitate perfectă, aleg primul index 

% Clasificarea Hardcodată (traducerea indexului in text)
% Litere mari (de tipar)
if vd==1 || vd==2
    character='A';
elseif vd==3 || vd==4
    character='B';
elseif vd==5
    character='C';
elseif vd==6 || vd==7
    character='D';
elseif vd==8
    character='E';
elseif vd==9
    character='F';
elseif vd==10
    character='G';
elseif vd==11
    character='H';
elseif vd==12
    character='I';
elseif vd==13
    character='J';
elseif vd==14
    character='K';
elseif vd==15
    character='L';
elseif vd==16
    character='M';
elseif vd==17
    character='N';
elseif vd==18 || vd==19
    character='O';
elseif vd==20 || vd==21
    character='P';
elseif vd==22 || vd==23
    character='Q';
elseif vd==24 || vd==25
    character='R';
elseif vd==26
    character='S';
elseif vd==27
    character='T';
elseif vd==28
    character='U';
elseif vd==29
    character='V';
elseif vd==30
    character='W';
elseif vd==31
    character='X';
elseif vd==32
    character='Y';
elseif vd==33
    character='Z';

% Litere mici (de mână)
elseif vd==34 || vd==35
    character='a';
elseif vd==36 || vd==37
    character='b';
elseif vd==38
    character='c';
elseif vd==39 || vd==40
    character='d';
elseif vd==41 || vd==42
    character='e';
elseif vd==43 || vd==44
    character='f';
elseif vd==45 || vd==46
    character='g';
elseif vd==47 || vd==48
    character='h';
elseif vd==49
    character='i';
elseif vd==50 || vd==51
    character='j';
elseif vd==52
    character='k';
elseif vd==53 || vd==54
    character='l';
elseif vd==55
    character='m';
elseif vd==56
    character='n';
elseif vd==57 || vd==58
    character='o';
elseif vd==59
    character='p';
elseif vd==60 || vd==61
    character='q';
elseif vd==62 || vd==63
    character='r';
elseif vd==64
    character='s';
elseif vd==65
    character='t';
elseif vd==66
    character='u';
elseif vd==67 || vd==68
    character='v';
elseif vd==69
    character='w';
elseif vd==70
    character='x';
elseif vd==71 || vd==72
    character='y';
elseif vd==73
    character='z';

% Cifre
elseif vd==74 || vd==84
    character='0';
elseif vd==75
    character='1';
elseif vd==76
    character='2';
elseif vd==77
    character='3';
elseif vd==78
    character='4';
elseif vd==79
    character='5';
elseif vd==80 || vd==85
    character='6';
elseif vd==81
    character='7';
elseif vd==82 || vd==86
    character='8';
elseif vd==83 || vd==87
    character='9';
else
    character='?'; %Daca nu recunoaste nimic pun '?'
end

end