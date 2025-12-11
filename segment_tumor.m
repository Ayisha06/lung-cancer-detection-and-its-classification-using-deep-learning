function out=segment_tumor(in)

initImage=in;
[B, A] = imhist(initImage);
C=A.*B;
J=A.*A;
E=B.*J;
n=sum(B);
Average=sum(C)/sum(B);
var=sum(E)/sum(B)-Average*Average;
standDev= (var)^0.5;
thresholdValue = Average+0.5*standDev;
bwImage = initImage > thresholdValue;

 
imshow(bwImage)
title('binary image');
NewImage=bwImage;
J = -bwdist(~NewImage);
figure
imshow(J,[])
Ld = watershed(J);
figure
 Lrgb = label2rgb(Ld, 'jet', 'w', 'shuffle');
imshow(Lrgb)
title('watershed image');
bw2 = NewImage;
bw2(Ld == 0) = 0;

mask = imextendedmin(J,1500);
 
 
D2 = imimposemin(J,mask);
Ld2 = watershed(D2);
bw3 = NewImage;
bw3(Ld2 == 0) = 0;
 
%%%%%%%%%%%%%%%%%%%%%%
bwImage=bw3;
bigMask = bwareaopen(bwImage,2000);
finalImage = bwImage;
finalImage(bigMask) = false;

bwImage=bwareaopen(finalImage,150);

labeledImage = bwlabel(bwImage, 8); 
RegionMeasurements = regionprops(labeledImage, initImage, 'all');
Ecc = [RegionMeasurements.Eccentricity];
RegionNo = size(RegionMeasurements, 1);
allowableEccIndexes =  (Ecc< 0.95);
keeperIndexes = find(allowableEccIndexes);
RegionImage = ismember(labeledImage, keeperIndexes);
bwImage=RegionImage;
figure
imshow(bwImage);
title('cancer spot');
 out=bwImage;

%%%%%
clear labeledImage;
clear RegionMeasurements;
clear RegionNo;

labeledImage = bwlabel(bwImage, 8); 
RegionMeasurements = regionprops(labeledImage, initImage, 'all');
figure
imshow(initImage);
title('Outlines'); 
axis image; 
hold on;
boundaries = bwboundaries(bwImage);
numberOfBoundaries = size(boundaries, 1);
for k = 1 : numberOfBoundaries
	thisBoundary = boundaries{k};
	plot(thisBoundary(:,2), thisBoundary(:,1), 'r', 'LineWidth', 3);
end

end