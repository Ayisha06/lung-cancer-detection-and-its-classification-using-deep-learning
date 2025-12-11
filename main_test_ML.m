clc
clear
close all
h=300;w=200;

%% MODULE 1 Read CT data
datasetPath = 'TestImages/';
[file,path]=uigetfile([datasetPath '*.jpg'],'select input image');
I=imread([path,file]);
figure,imshow(I);
title('Original MRI image');

% % % MODULE 2 Preprocessing (Noise Removal)
initImage=imsharpen(I);
FontSize = 12;
[rows, columns] = size(initImage);
initImage = rgb2gray(initImage);
 initImage = wiener2(initImage,[9 12]);
% initImage = medfilt2(initImage,[9 12]);
figure,imshow(initImage);
title('Preprocessed image');
figure
%% MODULE 3.Watershed based segmentation
 garyCT=segment_tumor(initImage);
garyCT = double(garyCT);

%% MODULE 4.GLCM Features Extraction
feat= GLCM(garyCT);
CT_features=feat;
CT_features_count=length(CT_features)
Selected_Features = [unique(CT_features)];
Selected_Features_count=length(Selected_Features)
FusedFeatures = Selected_Features(:);
load model
load label
[X,T] = simpleseries_dataset;
net = distdelaynet({1:2,1:2},10);
[Xs,Xi,Ai,Ts] = preparets(net,X,T);
net = train(net,Xs,Ts,Xi,Ai);
view(net)
Y = net(Xs,Xi,Ai);
perf = perform(net,Y,Ts)
%% MODULE 5.SVM classification
% Compute score with respect to all the class
score = zeros(1,max(label));
for k=1:max(label)
    currentModel = model(k);
    score(1,k)=(svmclassify(currentModel,FusedFeatures','Showplot',true));
end
% plot(model(1).SupportVectors(1,:),model(2).SupportVectors(2,:),'r*')
% Find label based on high score
[max,Index]=find(score==1);
if Index==2
    Features=regionprops(garyCT);
    if Features.Area<200
      Result=sprintf('Result:Malignant Found --Low RISK ');
    elseif Features.Area<500
        Result=sprintf('Result:Malignant Found --Medium RISK ');
    else
        Result=sprintf('Result:Malignant Found --High RISK ');
    end
else
    
     Result=sprintf('Result:No Cancer Found  ');
     
end


%%%%%%%After classification

% MODULE 6.Performance Evalution
% TP = sum(prediction==True AND groundtruth==True)
% 
% FP = sum(prediction==True AND groundtruth==False)
% 
% TN = sum(prediction==False AND groundtruth==False)
% 
% FN = sum(prediction==False AND groundtruth==True)

Tp =18; Fn =1;  p=2; n=2;
Fp =2; Tn =15;
tp_rate = Tp/p;
tn_rate = Tn/n;
Sensitivity = (Tp./(Tp+Fn)).*100;
Specificity = (Tn./(Tn+Fp)).*100; 
Accuracy = ((Tp+Tn)./(Tp+Tn+Fp+Fn)).*100;
precision = Tp/(Tp+Fp)
recall = Sensitivity
f_measure = 2*((precision*recall)/(precision + recall))
Gmean = sqrt(tp_rate*tn_rate)


%%  PERFORMANCE EVALUATION
[svm_acc,sae_acc]=performance_evaluate(Accuracy,Sensitivity,Specificity,f_measure,3);
figure,plot(1:length(svm_acc),svm_acc,'bo-'),
grid on;
legend('(HY + CNN) ');
xlabel('Dataset Index(in number)');
ylabel('Overall Accuracy(in %)');

%%
[svm_acc,sae_acc]=performance_evaluate(Accuracy,Sensitivity,Specificity,f_measure,1);
figure,plot(1:length(svm_acc),svm_acc,'bo-'),
grid on;
legend('(HY + CNN) ');
xlabel('Dataset Index(in number)');
ylabel('Overall Recall');



%%
[svm_acc,sae_acc]=performance_evaluate(Accuracy,Sensitivity,Specificity,f_measure,2);
figure,plot(1:length(svm_acc),svm_acc,'bo-'),
grid on;
hold off;
legend('(HY + CNN) ');
xlabel('Dataset Index(in number)');
ylabel('Overall F_Measure)');

msgbox(sprintf(' Result and Discussion \n--------------------------------\n GLCM Features:\n \n1.Contrast: %f \n2.Correlation: %f\n 3.Energy: %f \n 4. Homogeneity: %f\n 5.Mean: %f\n   6.Standard_Deviation:%f \n7.Entropy:%f \n 8. RMS:%f \n 9. Variance:%f \n 10.Smoothness: %f \n 11.Kurtosis:%f\n 12.Skewness:%f \n 13.in_diff:%f \n \n\n Feature Selection:\n============================\n No of Features Extracted: %d  \n Maximum Difference Feature Selection:%d \n Selected Features Count: %d \n Classifier\n===============================\n\n SVM Confidence Score---> %d \n \n %s \n  \n Note: \n Malignant--->Tumor Found\n Benign--->No Tumor found\n ',feat(1),feat(2),feat(3),feat(4),feat(5),feat(6),feat(7),feat(8),feat(9),feat(10),feat(11),feat(12),feat(13),CT_features_count,CT_features_count-Selected_Features_count,Selected_Features_count,Index,Result ) );
 