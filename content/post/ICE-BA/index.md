---
categories: ["SLAM"]
author: "milaiai"
title: "ICE-BA"
image: "/img/cover.jpg"
draft: true
date: 2024-12-28
description: "ICE-BA"
tags: ["SLAM"]
archives: ["2024/12"]
---

# Build
## Dependences
- OpenCV 3.x
```sh
export OpenCV_DIR=<OpenCV_3.x_path>
```
- Glog 原版本使用的是系统案装的版本，不能由CMakeList指定，可改为
```sh
find_package(glog REQUIRED) #glog 是小写，不是大写
target_link_libraries(OF
    glog::glog
}
```
## run
```sh
./script/run_ice_ba_stereo.sh
```

# Macros

- ``__ARM_NEON__``
- WQ_TIMING_ADD
- FLAGS_multithread_GBA

```sh
if (FLAGS_multithread_GBA)
{
	m_internal->m_GBA.Initialize(this, 0);
}
else
{
	m_internal->m_GBA.Initialize(this, (serial >> 8) & 255);
}
```


# 数据结构

## Variables

```cpp
std::queue<IBA::RelativeConstraint> loop_info;
```

## IBA::CameraIMUState

```cpp
struct CameraIMUState
{
    CameraPose C; // camera pose
    float v[3];	  // velocity, v[0] = FLT_MAX for unknown velocity
    float ba[3];  // acceleration bias, ba[0] = FLT_MAX for unknown acceleration bias
    float bw[3];  // gyroscope bias, bw[0] = FLT_MAX for unknown gyroscope bias
};
```

## IBA::CameraPose

```cpp
struct CameraPose
{
    float R[3][3]; // rotation matrix, R[0][0] = FLT_MAX for unknown camera pose, Rcw
    float p[3];	   // position, pw
};				   // for a 3D point in world frame X, its coordinate in camera frame is obtained by R * (X - p)
```

## IBA::Point2D

```cpp
struct Point2D
{
    float x[2];	   // feature location in the original image
    float S[2][2]; // covariance matrix in the original image
    static Point2D from(const cv::Point2f &pt);
    static cv::Point2f to(const Point2D &p);
};
```

## IBA::Point3D

```cpp
struct Point3D
{
    int idx;	// global point index in front end, need idx2ix[] in backend.
    float X[3]; // 3D position, X[0] = FLT_MAX for unknown 3D position
};
```

## IBA::MapPoint

```cpp
struct MapPoint
{
    Point3D X;							 // X[0] = FLT_MAX for front-end.
    std::vector<MapPointMeasurement> zs; // left keypoint or (left, right) keypoint pair.
};
```

KF: std::vector<MapPoint> Xs: 只保存新观测到的点

## IBA::MapPointMeasurement

```cpp
struct MapPointMeasurement
{
    union
    {
        int iFrm; // frame ID
        int idx;  // global point ID
    };
    Point2D x;
    #ifdef CFG_STEREO
    ubyte right;
    #endif
};
```

## ImuData

```cpp
class ImuData
{
    Eigen::Vector3f accel;
    Eigen::Vector3f ang_v;
    float time_stamp;
    double d_time_stamp;
};
```

## IBA::IMUMeasurement

```cpp
struct IMUMeasurement
{
    float a[3]; // acceleration
    float w[3]; // gyroscope
    float t;	// timestamp
};
```



## InputType

```cpp
enum InputType
{
    IT_LOCAL_FRAME,
    IT_KEY_FRAME,
    IT_KEY_FRAME_SERIAL,
    IT_DELETE_KEY_FRAME,
    IT_DELETE_MAP_POINTS,
    IT_UPDATE_CAMERAS,
    IT_UPDATE_CAMERAS_SERIAL
};
```

## IBA::IBADepth

```cpp
struct IBADepth
{
    float d;  // inverse depth, d = 0 for unknown depth
    float s2; // variance
};
```

## Frame

```cpp
class Frame
	{
		Tag m_T;								// tag of frame: index, timestamp, filename...
		Depth::InverseGaussian m_d;
		//m_Zs,m_zs(see PushFeatureMeasurements): m_zs store tracking features from different DeteckedKeyFrame, the feature range(based on m_zs) of one key frame is stored in m_Zs;
		std::vector<Measurement> m_Zs;			// summary of measurement in local/key frames (m_LFs/m_KFs), each measurement has:
												// m_iKF(corresponding key-frame index in m_KFs), m_ik, m_iz1(start point index), m_iz2(end point index)
		std::vector<FTR::Measurement> m_zs;		// individual feature measurements, including: m_iKF(keyframe index)/m_id/m_ix(point index): index; m_z: feature point 2d;
												// m_W: 2x2 SymmetricMatrix2x2; m_zr: feature point 2D in right camera; m_Wr: symmetric matrix of points in right camera
		//m_iKFsMatch is simillar to m_Zs, difference: m_Zs ordered by push queue, m_iKFsMatch ordered by KF index(see PushFeatureMeasurements);
        //              key-frames index set of source-KeyFrames and Co-Vis KeyFrames; ascending order (see LocalBundleAdjustor::SearchMatchingKeyFrames called by LocalBundleAdjustor::SynchronizeData)
        //              both the keyframe before or after current keyframe, convert to double-direction link in GlobalBundleAdjustor.PushKeyFrame.
        //              while m_Zm only record the track and co-vis keypoint of the keyframe before current keyframe.
		std::vector<int> m_iKFsMatch;
		int m_iKFNearest;	// the nearest keyframe
	};
```

## IBA::KeyFrame

```cpp
struct KeyFrame
{
    int iFrm;							 // frame index, -1 for invalid keyframe
    CameraPose C;						 // initial camera pose of keyframe
    std::vector<MapPointMeasurement> zs; // feature measurements of keyframe, left and right is seperated which is different to Xs.
    std::vector<MapPoint> Xs;			 // new map points, Detecte KeyPoint, Each MapPoint is a left keypoint or a pair of (left, right);
    IBADepth d;							 // a rough depth estimate
    std::string sFileName;

    bool isKeyFrame(void) { return iFrm != -1; }
};
```

## IBA::Global_Map

```cpp
struct Global_Map
{
    std::vector<int> iFrmsKF;					// keyframe id, frame indexes of those keyframes whose camera pose
    std::vector<std::vector<int>> CovisibleKFs; // New covisions maybe added after update
    // has been updated since last call
    std::vector<CameraPose> CsKF; //  camera poses corresponding to iFrmsKF
    std::vector<Point3D> Xs;	  // updated 3D points since last call
};
```

## IBA::CurrentFrame

```cpp
struct CurrentFrame
{
    int iFrm;							 // frame index
    CameraIMUState C;					 // initial camera/IMU state of current frame
    std::vector<MapPointMeasurement> zs; // feature measurements of current frame
    std::vector<IMUMeasurement> us;		 // IMU measurements between last frame and current frame;
    // the timestamp of first IMU must be the same as last frame
    float t;							 // timestamp of current frame, should be greater than the timestamp of last IMU
    IBADepth d;							 // a rough depth estimate for current frame
    // (e.g. average over all visible points in current frame)
    std::string fileName;				 // image file name, just for visualization
    #ifdef CFG_STEREO
    std::string fileNameRight;
    #endif
};
```

## IBA::SlidingWindow

```cpp
struct SlidingWindow
{
    std::vector<int> iFrms;			  // frame indexes of those sliding window frames whose
    // camera/IMU state has been updated since last call
    std::vector<CameraIMUState> CsLF; // camera/IMU states corresponding to iFrms
    std::vector<int> iFrmsKF;		  // frame indexes of those keyframes whose camera pose
    // has been updated since last call
    std::vector<CameraPose> CsKF;	  // camera poses corresponding to iFrmsKF
    std::vector<Point3D> Xs;		  // updated 3D points since last call
};
```



## 

# 重要的类

- Internal
- InputLocalFrame

```cpp
class InputLocalFrame : public FRM::Frame
{
    public:
    inline InputLocalFrame() : FRM::Frame() {}
    inline InputLocalFrame(const InputLocalFrame &ILF) { *this = ILF; }
    inline InputLocalFrame(const FRM::Frame &LF, const AlignedVector<IMU::Measurement> &us, const Camera &C) : FRM::Frame(LF)
    {
        m_us.Set(us);
        m_C_MKKK = C;
    }
    public:
    AlignedVector<IMU::Measurement> m_us;	// vector of IMU measurements(m_a, m_w)
    Camera							m_C_MKKK;	// camera parameters: intrinsic, extrinsic, IMU bias
};
```

- CameraLF

```cpp
class CameraLF
{
    public:
    Camera		m_C;	// camera parameters: intrinsic, extrinsic, IMU bias
    FRM::Tag	m_T;	// frame number, time stamp, image file name
};

```

- MapPointIndex

```cpp
class MapPointIndex
{
    public:
    inline MapPointIndex() {}
    inline MapPointIndex(const int iFrm, const int idx, const int ix) : m_iFrm(iFrm), m_idx(idx), m_ix(ix) {}
    inline bool operator < (const MapPointIndex &idx) const
    {
        return m_iFrm < idx.m_iFrm || (m_iFrm == idx.m_iFrm && m_idx < idx.m_idx);
    }
    inline void Set(const int iFrm, const int idx, const int ix)
    {
        m_iFrm = iFrm;
        m_idx = idx;
        m_ix = ix;
    }
    public:
    int		m_iFrm;
    int		m_idx;		//Global CLSID;
    int		m_ix;		//Relative MapPoint Index(start at 0) on m_iFrm;
};
```

- FeatureMeasurement

```cpp
class FeatureMeasurement
{
    public:
    inline bool operator < (const FeatureMeasurement &z) const
    {
        return m_id < z.m_id
            #ifdef CFG_STEREO
            || (m_id == z.m_id && !m_right && z.m_right)
            #endif
            ;
    }
    inline bool operator < (const int id) const
    {
        return m_id < id;
    }
    public:
    int						m_id;
    ::Point2D				m_z;		//rectified point;
    SymmetricMatrix2x2f m_W;
    ubyte					m_right;
};

```

## Solver

- ``class Internal *m_internal;``

- Create

  Initialize m_internal, GBA and LBA.
  
  ```cpp
  m_internal = new Internal();
  m_internal->m_GBA.Initialize(this, 0);
  m_internal->m_GBA.Initialize(this, 0);
  ```

- FeatureTrackDetector
- ImgFeaturePropagator
- LocalBundleAdjustor
- Configurator
- LoopClosing

# 程序模块

## backendInitialization

- create solver

```cpp
solver->Create(to_iba_calibration(duo_calib_param), 257, FLAGS_iba_param_path);
```

- set callback

```cpp
typedef std::function<void(const int, const float)> IbaCallback;
solver->SetCallbackLBA([&](const int iFrm, const float ts){
    IBA::SlidingWindow sliding_window;
	solver->GetSlidingWindow(&sliding_window);
    const IBA::CameraIMUState& X = sliding_window.CsLF.back();
    const IBA::CameraPose& C = X.C;
}
```

- ``solver->Start()``

```cpp
m_internal->m_LBA.Start();
m_internal->m_GBA.Start();
m_internal->m_nFrms = 0;
```



## frontendRun

## backendRun

## IBA::create_iba_frame

- 将前端检测到的特征点装入 ``std::vector<MapPointMeasurement> zs``

- 判断是否是关键帧

  ```cpp
  IBA::MapPointMeasurement mp_mea;
  CF.zs.push_back(mp_mea);
  
  std::vector<MapPoint> Xs;
  
  IBA::MapPoint mp;
  mp.zs.push_back(mp_mea);
  KF.Xs.push_back(mp); // 只保存最新观测
  ```

## Internal::PushCurrentFrame

# 数据集

```cpp
size_t load_image_data(const string& image_folder,
                       std::vector<string> &limg_name,
                       std::vector<string> &rimg_name)
size_t load_imu_data(const string& imu_file_str,
                     std::list<XP::ImuData>* imu_samples_ptr,
                     uint64_t &offset_ts_ns)
void load_asl_calib(const std::string &asl_path,
                    XP::DuoCalibParam &calib_param)                    
```

# Notes

- IBA.cpp

```cpp
if (false && lastkeyframe_detect_track_iou_covisibility.size() > 10)
```

