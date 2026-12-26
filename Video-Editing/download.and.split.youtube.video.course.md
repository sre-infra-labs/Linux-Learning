# Split Video on disk into multiple videos under [Chapter(s)/][Lesson(s)]

Folder ->  /stale-storage/Study-Zone/Cloud & DevOps/DevOps & System Design/Kubernetes for Beginners by MPrashant
YouTube URL -> https://youtu.be/rBeyHDKLVqM
Video file in above folder (already downloaded) -> 
Output Naming -> chp_NN - Chapter_Name/lsnNNN - Lesson_Name.mkv
#Output Naming -> lsn_NN - Lesson_Name.mkv

Cut by stream copy (-c copy): each clip starts on the keyframe at or before the chapter/lesson start, so it may begin up to ~0.5 s early.
Video lsn number should always increase irrespective of chapter.

## Ignore below yt-dlp commands to download youtube video.
```bash
# Check available formats
yt-dlp --cookies-from-browser brave --js-runtimes node -F https://youtu.be/rBeyHDKLVqM

# How to choose Video + Audio format
    # Choose VIDEO based on RESOLUTION + FPS + VBR
    # Choose AUDIO with ACODEC = 'opus' and highest VBR
yt-dlp --cookies-from-browser brave --js-runtimes node -f 313+251 https://youtu.be/rBeyHDKLVqM
```

# Video sections [Chapter(s)/][Lesson(s)]

00:00:00 Intro
00:02:21 What is kubernetes?
00:02:53 What is orchestration?
00:04:07 Use case of kubernetes
00:06:36 Architecture of kubernetes
00:10:01 what is a pod
00:10:59 components of k8
00:15:55 Installation of K8 on Windows
00:24:08 Installation of K8 on MAC
00:31:10 Installation of K8 on Linux
00:37:08 Quick overview of our k8 setup
00:39:05 Deployment of nginx
00:45:48 Summary of commands used
00:49:35 Demo Webapp Project
00:59:04 Deployment of our Webapp
01:03:11 Exposing PORT using service
01:04:41 Rollout in K8
01:10:33 Rollback in K8
01:13:35 Self-Healing in K8
01:20:26 Scaling our App
01:25:03 YAML config for deployment and service
01:41:53 Overview of Multi-container app
01:49:55 Deployment of Multi-container app
01:51:12 Multiple containers in single POD
01:59:09 Single K8 Config File
02:00:19 Multiple containers in Separate POD
02:10:20 ConfigMaps
02:21:07 Volume and Data
02:30:05 Persistent Volume
02:49:47 HostPath Volume


