+++
author = "Yubao"
title = "DBoW"
date = "2025-06-15"
description = "DBoW"
tags = [
    "SLAM",
    "Database",
]
categories = [
    "SLAM",
]
image = "http://doriangalvez.com/images/bowchart.png"
draft = false
+++

# Source
- [dorian3d/DLoopDetector](https://github.com/dorian3d/DLoopDetector)
- [dorian3d/DBoW2](https://github.com/dorian3d/DBoW2)

# BOW
Bag of Words本是用于文本检索，后被引用与图像检索，和SIFT等出色的局部特征描述符共同使用（所以有时也叫Bag of Feature，BOF）

![](https://images2015.cnblogs.com/blog/1138886/201707/1138886-20170710084910790-282363281.png)

但是随着图像数据库的扩大，图像数据增加，所使用的码书规模也越来越大，K-means的效率就比较低了。为了改善大规模图像检索场景下的图像检索效果，有人提出了Vocabulary Tree（VT）算法，它是对BoW算法的一种改进算法，也就是我们现在常看见的分层量化的BoW算法。按照VT论文表述，这种算法不用进行图像表达向量的相似性计算，而是根据倒排文件系统进行打分，按照打分的高低进行排序，获得最相似的图像，至于怎么打分，这里就不多说了，从图上可以看出来。倒排文件存储就是每个叶子结点下有哪些对应的图像。
![](https://images2015.cnblogs.com/blog/1138886/201707/1138886-20170710084822134-1987733953.png)


# Kmeans++算法
 Kmeans++算法是7基于Kmeans改进而来，主要改进点在于中心点的初始化上，不像原始版本算法的随机生成，它通过一些策略使得k个初始中心点彼此间距离尽量地远，以期获得这些中心点具有更好的代表性，有利于后面的分类操作的效果。
# Demo

可以看到demo中程序作了下面几件事：

1）提取图像集的特征

2）建立了一个vocabulary


3）利用vocabulary计算图像之间的相似度

4）保存vocabulary

demo.cpp中调用loadFeatures()，使用opencv中的ORB提取特征点和描述子，每幅图像得到一个cv::Mat类型的保存了多个描述子数据；changeStructure()之后会把它转换为vector<cv::Mat>，即一个Mat代表一个描述子，一个vector<cv::Mat>代表一幅图像的描述子序列

testVocCreation()中主要包括五步：创建字典对象，构造字典，利用字典将图像转换为BowVector对象，计算图像间的相似度，保存字典。

1）创建字典对象

 OrbVocabulary voc(k, L, weight, score);声明了层数为3，每一个父节点聚类数目为9的字典，权值计算使用TF_IDF，计算图像间相似度时使用L1范数方式。构造函数内部会调用createScoringObject()构造用于计算图像间相似度的L1Scoring类对象。

2）构造字典

 现在看TemplatedVocabulary构造vocabulary tree的create()函数，demo中对描述子序列做了重排操作，使得std::vector<std::vector<TDescriptor> > &training_features中的每个元素代表的都是一个256bit的二进制特征描述子。

 首先，计算建立k分支，L层的tree会产生多少个节点并为m_nodes分配空间。之后调用getFeatures()把类似于二维数组的cv::Mat集合保存到了一个cv::Mat结构中，行数就是描述子的数量，每一行都是一个256bit的二进制描述子。

 之后，m_nodes中先加入根节点，然后HKmeansStep()把这些nodes组织为vocabulary tree的形式。基本原理是迭代利用Kmeans++算法聚类，算法原理在上一篇文章中已经叙述过，代码中Kmeans++迭代终止条件是分类状态不再发生改变。需要注意的是迭代中不同情况的处理：有些分支不一定扩展到第L层（整体特征数量不够多，或者分支上的特征数量不够多）；有时候分支中特征数量小于等于k，则不需要使用Kmeans++聚类。注意在聚类计算中，也为每个非根节点的父节点计算了一个特征描述子，计算方法是调用FORB::meanValue()求该父节点拥有的所有描述子的中值。

 得到了vocabulary tree，调用createWords()函数向成员变量vector<Node*> m_words填充代表word的叶子node数据。

 demo中使用TF_IDF权值，因此现在需要使用IDF计算word的权值，通过setNodeWeights()实现。由于输入变量是每幅图像的特征描述子，我们需要先把它们转换为word，调用void TemplatedVocabulary<TDescriptor,F>::transform

(const TDescriptor &feature, WordId &id) const实现，这个函数后面再详细讲。然后累计每个word拥有的特征数量Ni，IDF部分的权值就是log(N/Ni)，其中N是vocabulary tree中特征数量总和。

 由此，vocabulary tree的建立完毕，后面使用它将图像转换为BowVector的形式。

3）图像转换为BowVector对象

 首先需要使用特征提取算法得到图像的特征描述子，之后调用TemplatedVocabulary的transform()函数做转换。转换基本流程就是从根节点开始逐层地将图像特征描述子和节点自身的特征描述子使用FORB::distance()计算距离，取距离最小的节点作为迭代计算新的起点，直至找到一个叶子节点，也就是word。同时代码中会计算TF部分权值，得到各个word的权值。

4）计算图像相似度

得到两幅图像对应的BowVector对象后，调用score()（代码中调用L1Scoring::score()）计算两幅图像之间的相似度。

5）保存vocabulary tree

调用TemplatedVocabulary类的save()函数保存，其中会调用opencv的FileStorage类做操作，具体不再分析。

3 ORBSLAM2中的DBoW2

 ORBSLAM2中 对DBoW2做了一定的裁剪，最主要的是没有用到TemplatedDatabase和它的派生类，由于版本原因代码在一些地方有一点差异，但是原理部分相同。具体如何使用的，还没看到这一阶段，后面再总结分析吧。


# DBoW2

先介绍DBoW2中的两个概念：正向索引（Direct index）和逆向索引（Inverse index）

每一幅图像都被转换成一个词包向量v（bag-of-words vector），其特征点的描述子被从根节点到叶节点以最小化Hamming距离的方式传递下去。伴随着bag-of-words，还会维持一个inverse index，它为每一个word存储一个图像列表，表明它都在哪些图像中出现过。这方便了我们对image database的访问，只比较那些有相同word的图像即可。除此之外，这篇文章还使用了direct index，它为每一幅图像的特征都存储了与该特征相关联的第l层的节点（l的值预先给出）。

##  1. <a name=''></a>正向索引
- 正向索引：相对于图像而言，保存一幅图像中每个特征的索引和它在字典中所属的单词索引。意义在于当对两幅图像做涉及到特征点的匹配计算时，可以利用“属于同一单词索引的特征更有可能匹配“的设定规则，来加速匹配。

然后介绍这两种概念在DBoW2中的数据结构构造。对于正向索引，每幅图像对应一个FeatureVector对象，看一下FeatureVector的定义是class FeatureVector: public std::map<NodeId, std::vector<unsigned int> >，可以知道它就是一个NodeId和特征索引序列一一对应的std::map类。代码中定义了addFeature()操作用于更新这个map，且通过insert()操作保证了map中的内容是按照关键字（NodeId）升序排列的。

OrbDatabase中会加入多个图像记录，因此定义了  typedef std::vector<FeatureVector> DirectFile表示多条记录的正向索引。

##  2. <a name='-1'></a>逆向索引
- 逆向索引：相对于字典中的单词而言，保存该单词出现过的图像的图像索引，和该单词在图像中的权重。意义在于加速在OrbDatabase中根据相似度寻找相似图像的计算。
对于逆向索引，每一个索引对应一个IFRow对象，查看IFRow的定义为  typedef std::list<IFPair> IFRow，那么再查看IFPair的定义如下。

```cpp
 struct IFPair
 {
   EntryId entry_id;// database中的记录id
   WordValue word_weight;// 该IFPair代表的单词在记录id代表图像中的权重
   IFPair(){}
   IFPair(EntryId eid, WordValue wv): entry_id(eid), word_weight(wv) {}
   inline bool operator==(EntryId eid) const { return entry_id == eid; }
 };
```
  它其实就是一个<图像id，单词权值>的记录，由于OrbDatabase中有多条记录，所以一个单词对应着多条记录，使用std::listDBoW2算法 精析<IFPair> IFRow表示。同时已经建立了的OrbVocabulary对象中包含多个单词，因此定义typedef std::vector<IFRow> InvertedFile代表逆向索引，且InvertedFile的元素数量等于OrbVocabulary中单词的数量。

# OrbDatabase和OrbVocabulary

总结一下DBoW2中OrbDatabase和OrbVocabulary各自的用途。

OrbVocabulary需要一个图像集合输入，它会提取图像特征然后做聚类操作，形成一个很多表征一类特征的“单词”组成的词典。有了这个词典，我们可以用它将两幅输入图像做“图像-特征-BowVector对象”的转换，之后计算相似度。

OrbDatabase构造时需要一个OrbVocabulary对象作为输入，目的是得到已经聚类生成的“单词”。之后通过向OrbDatabase中加入图像记录的方式，来构造两个映射关系：正向索引和逆向索引，设计它们的目的都是为了加速匹配计算。逆向索引可加速在database中多幅图像中寻找与输入图像最为相似结果的运算过程。正向索引主要用在计算输入图像与备选图像间特征匹配关系时加快匹配速度。


# FORB

 类FORB派生自FClass，简单查看下FClass，它是一个虚类，定义了一些对描述子操作的函数，重要的包括（1）meanValue()：用于计算描述子集合的中值；（2）distance()：计算两个描述子之间的距离。

 FORB类是针对ORB检测到的描述子做操作函数的具体实现。我们提取得到的ORB描述子是一个指定长度的256bit的二进制序列，FORB::meanValue()计算的是多个256bit的二进制序列的中值。基本操作是对256bit中的每一位统计1的数量，然后根据1的数量是否超过描述子集合数量一半确定中值结果中该位是1还是0；FORB::distance()计算两个ORB描述子之间的汉明距离。

# BowVector类

 DBoW2中将图像最终转换为{(w1,weight1),(w2,weight2),...,(wn,weightn)}的形式，就对应着这里的BowVector。BowVector派生自public std::map<WordId, WordValue>，实际上就是public std::map<int, double>。有关std::map这里做简单介绍，map是STL中的一个关联容器，提供一对一（第一个称为关键字，在map中唯一，第二个可称为键值）的映射关系。map自动建立key-value的对应，能够快速插入/删除key-value记录，根据key快速获取对应的value。BowVector封装了增加元素的操作addWeight()，注意其中的插入操作确保了元素是按照key升序排列的，这对后面调用L1Scoring的score()方法计算相似度时提供了便利。BowVector还封装了normalize()函数用于对元素的value也就是单词的权值做归一化操作。

# GeneralScoring类

 作者定义了GeneralScoring虚类，定义了计算两个BowVector对象之间相似度的虚函数score()，并根据计算方法的不同派生了L1Scoring、L2Scoring等类，demo中用到了L1Scoring类。

 对于两个BowVector对象v1和v2，对象中各个元素已经按照关键字（wordId）升序排列，但对象间需要保证元素的关键字相同（对应同一个单词）时，才能计算其差异。因此需要通过一些手段做元素间关键字的对齐，代码中通过lower_bound()实现，对齐后权值间差异度计算通过下面的公式来计算，这样就得到了v1和v2的相似度。由于v1和v2会在计算前调用normalize()做归一化处理，score()的返回值在[0,1]之间，值越大代表相似度越高。

# OrbVocabulary类
查看代码，发现 OrbVocabulary是这样定义的

```cpp
typedef DBoW2::TemplatedVocabulary<DBoW2::FORB::TDescriptor, DBoW2::FORB>  OrbVocabulary;
```

TemplatedVocabulary是一个字典模板类，具体定义见TemplatedVocabulary.h，它定义了字典类的通用操作：字典的构造、保存、读取、将图像/特征转换为单词表示等。 OrbVocabulary中传入的类是DBoW2::FORB::TDescriptor和DBoW2::FORB，前者是描述子类型的定义，查看代码后发现就是cv::Mat（opencv中ORB得到的描述子使用cv::Mat保存）；后者前面已经介绍了。

回忆一下vocabulary tree的结构，如下图所示。有很多节点，同时只有叶子节点代表一个word。

![](https://img-blog.csdn.net/20180601093244844?watermark/2/text/aHR0cHM6Ly9ibG9nLmNzZG4ubmV0L2x3eDMwOTAyNTE2Nw==/font/5a6L5L2T/fontsize/400/fill/I0JBQkFCMA==/dissolve/70)

TemplatedVocabulary中定义了Node结构体用于保存节点信息，树中有很多节点，但只有叶子节点代表word，节点之间存在“父子”关系；
**父节点虽然不代表word，但也有自己的一个描述子，是为了加速特征转换为word的匹配过程。**
这样看Node中的各个元素定义就很清晰了。TemplatedVocabulary中的成员变量vector<Node> m_nodes用来保存生成的vocabulary tree。

另外由于vocabulary tree中node数量大于word，TemplatedVocabulary中还定义了成员变量vector<Node*> m_words，专门用于保存代表word的node，且索引从0开始，满足m_words[wid]->word_id == wid


# References
- [Bags of Binary Words for Fast Place Recognition in Image Sequences (Chinese)](https://blog.csdn.net/zhaodeming000/article/details/100165041)
- [本文为CSDN博主-Mega_Li](https://blog.csdn.net/lwx309025167/article/details/80565061)
- [DBoW2算法 精析](https://www.jianshu.com/p/13e04070171b)
- [ORBSLAM2学习（三）：DBoW2理论知识学习](https://blog.csdn.net/lwx309025167/article/details/80524020)
- [ORBSLAM2学习（四)：DBoW2源码分析（OrbVocabulary部分)](https://blog.csdn.net/lwx309025167/article/details/80528179)

