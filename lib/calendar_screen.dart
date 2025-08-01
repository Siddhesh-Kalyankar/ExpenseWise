import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:math';
import 'package:google_fonts/google_fonts.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  final Map<DateTime, List<String>> _events = {};
  final TextEditingController _eventController = TextEditingController();
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool isDarkTheme = true; // Default to dark theme

  @override
  void initState() {
    super.initState();

    var initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    var initializationSettingsIOS = DarwinInitializationSettings();
    var initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid, iOS: initializationSettingsIOS);
    flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  void _scheduleReminder(DateTime eventDate, String eventName) async {
    var scheduledNotificationDateTime = eventDate.add(Duration(seconds: 5));
    var androidPlatformChannelSpecifics = AndroidNotificationDetails(
        'your_channel_id', 'your_channel_name',
        importance: Importance.max, priority: Priority.high);
    var iOSPlatformChannelSpecifics = DarwinNotificationDetails();
    var platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iOSPlatformChannelSpecifics);

    await flutterLocalNotificationsPlugin.schedule(
      0,
      'Reminder for your event',
      eventName,
      scheduledNotificationDateTime,
      platformChannelSpecifics,
      androidAllowWhileIdle: true,
    );
  }

  Color _getRandomColor() {
    final Random random = Random();
    return Color.fromARGB(
        255, random.nextInt(256), random.nextInt(256), random.nextInt(256));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDarkTheme
          ? ThemeData.dark().copyWith(
              textTheme: GoogleFonts.poppinsTextTheme(
                Theme.of(context).textTheme.apply(bodyColor: Colors.white70),
              ),
            )
          : ThemeData.light().copyWith(
              textTheme: GoogleFonts.poppinsTextTheme(
                Theme.of(context).textTheme.apply(bodyColor: Colors.black87),
              ),
            ),
      home: Scaffold(
        body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDarkTheme
                      ? [Colors.deepPurple, Colors.black]
                      : [Colors.blueAccent, Colors.cyan],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 16),
                  Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 8,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TableCalendar(
                        firstDay: DateTime.utc(2010, 10, 16),
                        lastDay: DateTime.utc(2030, 3, 14),
                        focusedDay: _focusedDay,
                        selectedDayPredicate: (day) {
                          return isSameDay(_selectedDay, day);
                        },
                        onDaySelected: (selectedDay, focusedDay) {
                          setState(() {
                            _selectedDay = selectedDay;
                            _focusedDay = focusedDay;
                          });
                        },
                        eventLoader: (day) {
                          return _events[day] ?? [];
                        },
                        calendarStyle: CalendarStyle(
                          selectedDecoration: BoxDecoration(
                            color: isDarkTheme ? Colors.amber : Colors.blue,
                            shape: BoxShape.circle,
                          ),
                          todayDecoration: BoxDecoration(
                            color: isDarkTheme
                                ? Colors.deepPurpleAccent
                                : Colors.lightBlue,
                            shape: BoxShape.circle,
                          ),
                          defaultTextStyle: TextStyle(
                            color:
                                isDarkTheme ? Colors.white70 : Colors.black87,
                          ),
                        ),
                        headerStyle: HeaderStyle(
                          formatButtonVisible: false,
                          titleCentered: true,
                          titleTextStyle: GoogleFonts.poppins(
                            fontSize: 20.0,
                            color: isDarkTheme ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_selectedDay != null) ...[
                    Expanded(
                      child: ListView(
                        children: (_events[_selectedDay!] ?? []).map((event) {
                          return AnimatedContainer(
                            duration: Duration(milliseconds: 300),
                            child: Card(
                              color: _getRandomColor().withOpacity(0.8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.0),
                              ),
                              child: ListTile(
                                leading: Icon(
                                  Icons.event,
                                  color:
                                      isDarkTheme ? Colors.white : Colors.black,
                                ),
                                title: Text(
                                  event,
                                  style: GoogleFonts.poppins(
                                    color: isDarkTheme
                                        ? Colors.white
                                        : Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                subtitle: Text(
                                  'Scheduled Event',
                                  style: TextStyle(
                                    color: isDarkTheme
                                        ? Colors.white70
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: Padding(
          padding: const EdgeInsets.all(16.0),
          child: FloatingActionButton(
            backgroundColor: isDarkTheme ? Colors.amber : Colors.blue,
            onPressed: () => _addEventDialog(),
            elevation: 8,
            child: Icon(Icons.add),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: Icon(Icons.arrow_back,
              color: isDarkTheme ? Colors.amber : Colors.blue),
          onPressed: () {
            Navigator.pop(context); // Use Navigator.pop() to go back
          },
        ),
        Text(
          'Calendar',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: isDarkTheme ? Colors.white : Colors.black,
          ),
        ),
        IconButton(
          icon: Icon(isDarkTheme ? Icons.wb_sunny : Icons.nights_stay,
              color: isDarkTheme ? Colors.amber : Colors.blue),
          onPressed: () {
            setState(() {
              isDarkTheme = !isDarkTheme; // Toggle theme
            });
          },
        ),
      ],
    );
  }

  void _addEventDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkTheme ? Colors.grey[800] : Colors.white,
        title: Text('Add Event',
            style: TextStyle(color: isDarkTheme ? Colors.amber : Colors.blue)),
        content: TextField(
          controller: _eventController,
          style: TextStyle(color: isDarkTheme ? Colors.white : Colors.black),
          decoration: InputDecoration(
            hintText: 'Enter event title',
            hintStyle:
                TextStyle(color: isDarkTheme ? Colors.white54 : Colors.black54),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style:
                    TextStyle(color: isDarkTheme ? Colors.white : Colors.blue)),
          ),
          TextButton(
            onPressed: () {
              if (_eventController.text.isEmpty) return;

              setState(() {
                if (_events[_selectedDay!] != null) {
                  _events[_selectedDay!]!.add(_eventController.text);
                } else {
                  _events[_selectedDay!] = [_eventController.text];
                }
              });

              _scheduleReminder(_selectedDay!, _eventController.text);

              _eventController.clear();
              Navigator.pop(context);
            },
            child: Text('Add',
                style:
                    TextStyle(color: isDarkTheme ? Colors.white : Colors.blue)),
          ),
        ],
      ),
    );
  }
}

extension on FlutterLocalNotificationsPlugin {
  schedule(
      int i,
      String s,
      String eventName,
      DateTime scheduledNotificationDateTime,
      NotificationDetails platformChannelSpecifics,
      {required bool androidAllowWhileIdle}) {}
}
