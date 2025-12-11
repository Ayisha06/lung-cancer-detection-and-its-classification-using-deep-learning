clc
clear 
close all
% LOAD MRI AND PET IMAGE
MRIData = 'datasets/train/';

%% READ ALL FILES FROM DATASET
CTFiles = dir([MRIData '*.jpg']);


nums=1;tmp=1;
for t = 1:nums
    for i=1:length(CTFiles)
        CTFiles(i).name
        img = imread([MRIData CTFiles(i).name]);
        img=segment_tumor(img);
        CT_images{tmp}=img; tmp=tmp+1;
    end
end
for i=1:length(CT_images)
    
    %% MODULE 2.GLCM Features
    CT_Features=GLCM(double(CT_images{i})); 
    
    combinedFeatures = [unique(CT_Features)];
    %% MODULE 3.Feature selection based on LDA
%     [selectedFeatures,t1] = LDA_features(combinedFeatures); 
    %% MODULE 4.PCNN Fusion
%     cF=PCNN_large_arrange(selectedFeatures,2,1,1,t1); 
    FusedFeatures(i,:)=combinedFeatures(:);
end

%% MODULE 5.SVM classification
label = [1 1 2 2 2 2 2 2 2 2 2 1 1 1 1 1 1 1 1 ];  %1.normal 2.abnormal
model  = multisvm(FusedFeatures,label);
%% SAVE LABEL AND MODEL FEATURES
save model model
save label label
display 'svm training completed'
display 'model saved'
display 'label vectors saved'

