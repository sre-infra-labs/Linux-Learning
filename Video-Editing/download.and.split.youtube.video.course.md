# Split Video on disk into multiple videos under [Chapter(s)/][Lesson(s)]

Folder ->  /stale-storage/Study-Zone/Cloud & DevOps/AWS/AWS by MPrashant
YouTube URL -> https://youtu.be/ov4WmWgQgsA
Video file in above folder (already downloaded) -> 
Output Naming -> chp_NN - Chapter_Name/lsnNNN - Lesson_Name.mkv
#Output Naming -> lsn_NN - Lesson_Name.mkv

Cut by stream copy (-c copy): each clip starts on the keyframe at or before the chapter/lesson start, so it may begin up to ~0.5 s early.
Video lsn number should always increase irrespective of chapter.

## Ignore below yt-dlp commands to download youtube video.
```bash
# Check available formats
yt-dlp --cookies-from-browser brave -F https://youtu.be/ov4WmWgQgsA
yt-dlp --cookies-from-browser brave --js-runtimes node -F https://youtu.be/ov4WmWgQgsA

# How to choose Video + Audio format
    # Choose VIDEO based on RESOLUTION + FPS + VBR
    # Choose AUDIO with ACODEC = 'opus' and highest VBR
yt-dlp -f 401+251 https://youtu.be/ov4WmWgQgsA
yt-dlp --cookies-from-browser brave --js-runtimes node -f 401+251 https://youtu.be/ov4WmWgQgsA
```

# Video sections [Chapter(s)/][Lesson(s)]

00:00:00 Intro of Course
00:00:33 What you will Learn?
00:05:45 Overview of Topics
00:07:03 What is Virtualization?
00:15:45 What is Cloud Computing?
00:28:21 What is AWS? 
00:39:28 AWS Account Setup
00:43:41 AWS IAM Service
01:09:00 AWS CLI Configuration
01:20:35 AWS EC2 Service
02:00:12 AWS EBS Service
02:39:56 AWS AMI
02:56:44 AWS ELB & ASG Service
03:38:14 AWS S3 Service
04:25:05 AWS RDS Service
04:55:53 AWS DynamoDB Service
05:24:01 AWS Lambda Function
05:46:24 AWS CloudFormation IAC
06:08:06 AWS Route53 Service
06:36:43 AWS CloudFront CDN
06:53:57 AWS VPC
07:27:16 AWS VPC Creation 
07:39:24 AWS Billing and Organization
07:47:18 AWS Amplify - Full Stack Web Demo
08:30:57 AWS ECS (Elastic Container Service)
08:48:27 AWS EKS (Elastic Kubernetes Servie)
09:16:05 Bonus Must learn Session
09:16:06 What is Terraform?
09:23:52 Understand DNS working with Practical
09:59:39 Understand SSL/TLS Certificates and Encryptions


