%% Unirea celor 3 baze de date (litere mari, mici, numere)

% Salvez cele 3 baze de date in variabile separate
big_files='Baza_Date_OCR1.mat';   
small_files='Baza_Date_OCR2.mat';   
number_files='Baza_Date_OCR3.mat'; 

% Incarc datele din cele 3 fisiere
bid_data=load(big_files);
small_data=load(small_files);
number_data=load(number_files);

% Lipesc cele 3 liste cu date
mask_img=[bid_data.mask_img, small_data.mask_img, number_data.mask_img];
mask_nume=[bid_data.mask_nume, small_data.mask_nume, number_data.mask_nume];

% Salvez totul intr-o singura baza de date mare
new_database_name='Baza_Date_OCR.mat';
save(new_database_name, 'mask_img', 'mask_nume');
