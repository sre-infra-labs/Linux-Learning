# Split Video on disk into multiple videos under [Chapter(s)/][Lesson(s)]

Folder ->  /stale-storage/Study-Zone/Cloud & DevOps/FreeCodeCamp - Design Software Systems Like a Senior Engineer – Complete Course
YouTube URL -> https://youtu.be/soTfFFIQQ8U
Video file in above folder (already downloaded) -> Design Software Systems Like a Senior Engineer – Complete Course [soTfFFIQQ8U].webm
Output Naming -> chp_NN - Chapter_Name/lsnNNN - Lesson_Name.mkv
#Output Naming -> lsn_NN - Lesson_Name.mkv

Cut by stream copy (-c copy): each clip starts on the keyframe at or before the chapter/lesson start, so it may begin up to ~0.5 s early.
Video lsn number should always increase irrespective of chapter.

## Ignore below yt-dlp commands to download youtube video.
```bash
# Check available formats
yt-dlp --cookies-from-browser brave -F https://youtu.be/soTfFFIQQ8U

# How to choose Video + Audio format
    # Choose VIDEO based on RESOLUTION + FPS + VBR
    # Choose AUDIO with ACODEC = 'opus' and highest VBR
yt-dlp -f 248+251 https://youtu.be/soTfFFIQQ8U
```

# Video sections [Chapter(s)/][Lesson(s)]

Section 1: System Design Framework
0:00:00 Why System Design Matters
0:02:16 Interview Formats Overview
0:09:14 The 5 Step Framework
18:24 Tradeoffs and Extensions

Section 2: System #1
0:23:55 Requirements and Capacity Planning
0:29:24 Architecture and Data Flows
0:35:23 API Design
0:40:04 Storage and Schema Design
0:44:37 Scaling to Millions

Section 3: System #2
0:50:52 Non-Functional Targets
0:58:22 Capacity Math and Architecture
1:11:02 API Design and Idempotency
1:22:34 Data Modeling and Inventory Logic
1:33:05 Concurrency and Race Conditions
1:34:44 Sharding, Caching and Scaling
1:40:41 Search at Scale (Elasticsearch)
1:45:19 Replication and Global Routing

Section 4: System #3
1:50:45 Scale Estimation
1:56:38 Architecture and Real Time Communication
2:07:04 Data Modeling and API Flows
2:13:10 Multi Device Sync and Offline Delivery
2:22:37 Fanout, Media Storage and CDN Delivery
2:31:44 Event Driven Architecture and Batch Processing
2:39:18 Encryption and Rate Limiting
2:49:45 Sharding and Cleanup Jobs
2:57:53 Failure Handling and Global Scaling
3:09:08 Feature Flags and Rollouts

3:11:14 How to Actually Get Better

# Chapter folder names (chp_NN - Chapter_Name)

| Folder | Source section | Lessons |
|---|---|---|
| Folder | Source section | Lessons |
|---|---|---|
| chp_01 - System Design Framework | Section 1 | lsn001–lsn004 (4) |
| chp_02 - Core Service Design and Scaling | Section 2 | lsn005–lsn009 (5) |
| chp_03 - Inventory, Concurrency and Global Search | Section 3 | lsn010–lsn017 (8) |
| chp_04 - Real-Time Messaging and Media Delivery | Section 4 | lsn018–lsn027 (10) |
| chp_05 - Getting Better at System Design | Closing lesson (no section header) | lsn028 (1) |

Lesson numbers run lsn001 to lsn028 across all chapters (28 lessons).

