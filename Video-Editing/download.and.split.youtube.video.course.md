# Split Video on disk into multiple videos under [Chapter(s)/][Lesson(s)]

Folder -> /stale-storage/Study-Zone/DBMS/Master MongoDB in One Video | Complete Beginner to Advanced Course | MPrashant
YouTube URL -> https://youtu.be/tww-gbNPOcA
Video file in above folder (already downloaded) -> Master MongoDB in One Video ｜ Complete Beginner to Advanced Course [Hindi] [tww-gbNPOcA].webm
#Output Naming -> chp_NN - Chapter_Name/lsnNNN - Lesson_Name.mkv
Output Naming -> chp_NN - Chapter_Name.mkv

Cut by stream copy (-c copy): each clip starts on the keyframe at or before the chapter/lesson start, so it may begin up to ~0.5 s early.
Video lsn number should always increase irrespective of chapter.

## Ignore below yt-dlp commands to download youtube video.
```bash
# Check available formats
yt-dlp --cookies-from-browser brave -F https://youtu.be/tww-gbNPOcA

# How to choose Video + Audio format
    # Choose VIDEO based on RESOLUTION + FPS + VBR
    # Choose AUDIO with ACODEC = 'opus' and highest VBR
yt-dlp -f 315+251 https://youtu.be/tww-gbNPOcA
```

# Video sections [Chapter(s)/][Lesson(s)]

00:00:00 Intro
00:02:24 What is MongoDB?
00:10:24 Mongodb Installation on Windows
00:15:15 Mongodb Installation on MAC
00:21:52 MongoDB Basic Queries
00:27:52 What is MongoDB ATLAS?
00:37:12 Create & Drop Database, Collection
00:41:26 CRUD Operations in Mongodb
00:44:26 CREATE
00:48:14 READ
00:56:11 UPDATE
01:13:06 DELETE
01:14:36 DataTypes in Mongodb
01:22:20 Operators in Mongodb
01:43:42 Cursor Method in Mongodb
01:49:49 Aggregate Framework in Mongodb
02:19:42 Aggregate with String Operators
02:34:32 Aggregate with Arithmetic Operators
02:49:45 Conditions (IF-ELSE) in mongodb
03:04:09 Variables in Mongodb
03:11:16 Data Modeling in Mongodb
03:26:22 Schema Validation in Mongodb
03:38:08 Indexes in Mongodb
03:48:03 Transactions in Mongodb
03:51:58 Sharding in Mongodb
03:55:26 Replica in Mongodb
03:58:33 Python with Mongodb SIMPLE PROJECT
04:16:20 Mongodb Interview Questions

