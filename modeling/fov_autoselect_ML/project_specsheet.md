# Automated FOV selection in the Adhesion Assay

## Motivation

Predict whether a field-of-view is suitable for data collection.

## Specs

Input: microscopy images
Output: FOV suitability score (thresholded to accept/reject)
Validation dataset: FOVs collected manually from previous experiments
Project success: >95% agreement with expert selections
Project impact: Successful deployment eliminates the final manual step in an otherwise automated assay.

## Introduction

The adhesion assay measures the force required to detach a microscopic bead, B, with surface modification, BM, from a substrate, S, with surface modification, SM. Sample detachments are collected by camera and are constrained to one field of view (FOV) per sample collection. A manual, laborious part of this process is FOV selection. The surface size for each sample collection is a 9 mm diameter circle, where the FOV comprises roughly one-hundredth of the available area. The challenge here is to automate the process for FOV selection using previously acquired image data for a variety of experiments (a previously filtered "good" dataset) and test against a set of previously acquired "mosaic" or "montage" datasets that image the entire well surface.

The assay is roboticized from the perspective of stage translation, so once the field selection is automated successfully (>95% agreement with expert selections), the entire assay can run unattended. 


## Architecture

The ML training should follow: Training images -> Preprocessing (normalization, augmentation) -> Convolutional-neural network (CNN) classifier -> FOV suitability score -> Threshold -> Accept/Reject


## Assay Integration / Acquisition Strategy

For further context, in experiments, the stage should translate across the well in a prescribed pattern, where collected images are thresholded against the Accept/Reject criteria. The collection pattern is undetermined as of yet, but will range from testing against the entire collected mosaic, to only selecting the center-most 5x5 image block, or maybe lissajous/spiral stage translation and collection from center until threshold is crossed. 

## Design Questions / Answers

### Prediction target: 
Binary (good/bad)?
Continuous score?
Ranking?
- Prefer a "suitability score", a numerical heuristic for which a set of images can be ranked and a threshold defines good/bad. This should not be difficult. I have a non-ML model that shows the global relationship reduces roughly to a power law model, but there's some decision-making necessary above/outside that relationship.

### Training labels:
Where do they come from?
How many images?
Class balance?

I have an entire collection comprising hundreds of images of previously run experiments where the FOV used for video collection was selected manually by the user (me). That collection *is* optimized because I was the filter that chose each FOV. As for class balance, in addition to optimal FOVs used to collect videos, I have hundreds of mosaic images that extend across the imaging well for dozens of sample wells. Most of those are likely "bad" images with some good (and fewer great) FOV candidates for video collection.

### Evaluation
What does the validation set look like?
What metric(s)?

The validation images are pretty clean, morphologically speaking, mostly large ball/circle style objects easily identifiable by standard image segmentation. The necessary relationship maximizes the number of beads and the bead-bead distance between them, with an edge boundry in the image where beads are best not seen, and a need to avoid clusters in the image. (One doublet is mostly fine). When I plot the bead count against the bead-bead distance for this set of "optimal" images, I get a reasonable power-law with some amount of noise. But, like I said, the needs here aren't limited to that relationship alone. 

### Baseline
What simple method will you beat?
(Random? Center FOV? Classical CV?)

The current method is manual--random searching along the well until something "looks right." This takes a lot of time. I can imagine taking a subset of images randomly distributed across the well (perhaps Gaussian sampling since the beads to tend to decrease in population from the center towards the edges), and assessing their fitness scores. Should one pass the threshold, that's the image we use. If none pass the threshold, we try another collection (avoiding regions already collected). If more than one pass the threshold, we take the highest score.

### Model

CNN from scratch?
Transfer learning?
Vision Transformer?

No CNN from scratch. I don't know what you mean by "Vision Transformer." Also don't know what you mean by "transfer learning".

## Framing

### Project 

This project predicts an FOV suitability score from microscopy images. Initial training uses expert-selected FOVs as positive examples, while candidate negative or lower-quality examples can be sampled from mosaic datasets. A classical segmentation-based scoring model provides the baseline, and a transfer-learning CNN is trained to approximate or improve expert FOV selection.

### Datasets

#### Positive examples: expert-selected FOVs from completed experiments.

A total of 35 experiments--"runs" or "slides"--are available for inspection. Each experiment contains 15 wells under various surface chemistries (conditions). Each well is equivalent to one FOV of data collection and are the first frames for videos collected to measure detachment forces. This provides 35 \* 15 = 525 images that are user-optimized for the assay.

For training the ML, I will use images collected over a set of 28 slides. The remaining slides will be used for validation purposes.

#### Negative / lower-quality examples

Mosaic datasets provide candidate FOVs spanning the full suitability range. Expert-selected images define the high-suitability target, while mosaic-derived candidates are scored or weakly labeled using segmentation-based heuristics.


### Labels

positive: expert-selected
gray zone: acceptable but suboptimal
negative/low-suitability: non-selected mosaic regions

### Computer Vision (CV) heuristic

Use your classical CV heuristic as a pseudo-labeler:

bead count
bead spacing
edge exclusion
cluster penalty

Then train the CNN to predict that suitability score. Later, compare top-ranked CNN picks against expert-selected FOVs.

Proposed heuristic is a suitability score, i.e., suitability = median_nearest_neighbor_distance x bead_count, where higher suitability is desirable. Should penalties be needed, the score equation changes to something like: 

Score = N × D
        − EdgePenalty
        − ClusterPenalty
        − FocusPenalty
        
The objective function encodes expert assessment of field suitability as a scalar quantity, allowing supervised learning to approximate the field-selection process directly from image data.
        
Lab Notebook
Project: Automated FOV Selection via Machine Learning
Status: Data preparation and baseline heuristic complete

Objective
---------
Develop a CNN-based model to predict FOV suitability directly from microscopy images, replacing manual field selection during adhesion assay setup.

Architecture
------------
- Separated project into two independent branches:
    1. Classical CV / heuristic branch
    2. CNN / ML branch
- Branches share only the prepared dataset and evaluation metrics.
- Classical branch serves as baseline and label generator.

Dataset
-------
- Reconstructed historical dataset from archived ZIP image stacks.
- Extracted only frame00001 from each video stack.
- Identified SMB/network race condition when extracting directly to NAS.
- Solution:
    ZIP (NAS) -> local temp -> rename -> NAS destination.

Dataset summary
---------------
35 experiments
15 wells per experiment
525 "expert-selected" FOV images
1024x768, 16-bit grayscale

Train / validation split
------------------------
- Split at experiment (plate) level.
- 80% train
- 20% validation
- Fixed random seed for reproducibility.

Data structures
---------------
FileTable
    File metadata

PlateTable
    Experiment metadata
    ML split assignment

ParticleTable
    Particle detections
    Nearest-neighbor statistics
    Aggregate image metrics

ImageTable
    Optional in-memory image cache

Classical CV
------------
Per-image measurements:
- Bead count
- Nearest-neighbor distances
- Mean / median NN distance
- Radius statistics

Suitability heuristic (v1)
--------------------------
SuitabilityScore =
    BeadCount × MedianNearestNeighborDistance

Rationale:
- Rewards larger bead populations.
- Rewards increased bead spacing.
- Produces one scalar score per FOV.

Validation
----------
Histogram:
- Approximately unimodal
- Roughly Gaussian
- Slight right skew

Qualitative inspection:
- Highest-scoring images visually match expert expectations.
- Lowest-scoring images exhibit sparse populations and/or clustering.

Conclusion
----------
SuitabilityScore v1 appears adequate as an initial regression target for CNN training.

Next steps
----------
1. Score full mosaic datasets.
2. Generate training labels from SuitabilityScore.
3. Build preprocessing pipeline.
4. Fine-tune transfer-learning CNN.
5. Compare CNN rankings against heuristic and expert selections.