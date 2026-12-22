---
title: "Metin's preprint on predicting resistance to synthetic lethal therapies"
date: 2026-10-21
image: images/news/26-10-21-metin-resistance.jpg
image_alt: "Overview of the approach: genome-wide CRISPR resistance screens across synthetic-lethal biomarker–target pairs are collected, candidate resistance genes are described using protein–protein interaction, essentiality, and expression features, and these features are evaluated for their ability to distinguish resistance from non-resistance genes."
author: colm
---

Congrats to Metin on his new preprint, now up on [bioRxiv](https://www.biorxiv.org/content/10.64898/2026.10.12.757986v1).

Many synthetic lethal (SL) therapies are now in clinical trials. As with all targeted therapies, resistance is likely to be a significant issue. In this work Metin asked whether we can predict the mechanisms of resistance in advance.

We curated genome-wide CRISPR resistance screens across 10 SL biomarker–target pairs and asked whether resistance genes share common features. A clear pattern emerged: resistance genes tend to have protein–protein or functional interactions with one or both SL partners. They also tend to be co-expressed with the drug target, and to be essential in some cell lines but not others. We combined all of these features into a random forest model and asked whether we could predict resistance for unseen SL pairs. It can — mean AUC ~0.72 on unseen pairs — outperforming any individual feature.

We then tested the model on resistance screens for two SL therapies that are in clinical trials and were not used for training: MTAP–PRMT5 (AUC 0.71) and ATM–ATR (AUC 0.74). In both cases the full model outperformed protein–protein interaction information alone.

We've made genome-wide resistance predictions for the 10 SL therapies currently in clinical trials available through an interactive resource, where you can query a resistance gene or a particular pair.

Does this replace the need for resistance screens? No, absolutely not — precision is low, because resistance genes are very rare. Nonetheless, it suggests that resistance is, to some extent, predictable, and as more screens become available we anticipate that predictive power will increase.

You can read the full preprint on [bioRxiv](https://www.biorxiv.org/content/10.64898/2026.10.12.757986v1). Thanks to our collaborators in the Lord lab at the Institute of Cancer Research, and to our funders, Research Ireland and AICRI.
