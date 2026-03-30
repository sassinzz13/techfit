import 'package:flutter/material.dart';
import '../Models/user.dart';
import 'game_screen.dart';

class LevelSelectionScreen extends StatefulWidget {
  const LevelSelectionScreen({super.key});

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  String _selectedDifficulty = 'Beginner';

  final List<Map<String, dynamic>> _difficulties = [
    {
      'name': 'Beginner',
      'icon': Icons.sentiment_satisfied,
      'color': Colors.green,
      'stages': 10,
      'questions': 10,
    },
    {
      'name': 'Intermediate',
      'icon': Icons.trending_up,
      'color': Colors.orange,
      'stages': 20,
      'questions': 15,
    },
    {
      'name': 'Advanced',
      'icon': Icons.whatshot,
      'color': Colors.red,
      'stages': 30,
      'questions': 20,
    },
  ];

  static const List<Map<String, dynamic>> _beginnerPool = [
    {
      'question': 'What does CPU stand for?',
      'options': [
        'Central Process Unit',
        'Central Processing Unit',
        'Computer Personal Unit',
        'Control Processing Unit',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which of the following is an input device?',
      'options': [
        'Monitor',
        'Printer',
        'Keyboard',
        'Speaker',
      ],
      'correctAnswer': 2,
    },
    {
      'question': 'What is the main function of a computer?',
      'options': [
        'To play games only',
        'To process data',
        'To watch videos only',
        'To store food',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which device is used to display information',
      'options': [
        'Keyboard',
        'Mouse',
        'Monitor',
        'Scanner',
      ],
      'correctAnswer': 2,
    },
    {
      'question': 'What does RAM stand for?',
      'options': [
        'Random Access Memory',
        'Read Access Memory',
        'Rapid Access Machine',
        'Readable Access Memory',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'Which of the following is software?',
      'options': [
        'Mouse',
        'Keyboard',
        'Microsoft Word',
        'Monitor',
      ],
      'correctAnswer': 2,
    },
    {
      'question': 'What is the brain of the computer?',
      'options': [
        'Hard Drive',
        'RAM',
        'CPU',
        'Monitor',
      ],
      'correctAnswer': 2,
    },
    {
      'question': 'Which device is used to print documents?',
      'options': [
        'Scanner',
        'Printer',
        'Monitor',
        'Speaker',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is the full meaning of IT?',
      'options': [
        'Internet Technology',
        'Information Technology',
        'Intelligent Technology',
        'Integrated Technology',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which of the following is an operating',
      'options': [
        'Google Chrome',
        'Windows',
        'Microsoft Word',
        'Facebook',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which storage device keeps files',
      'options': [
        'RAM',
        'Monitor',
        'Hard Drive',
        'Keyboard',
      ],
      'correctAnswer': 2,
    },
    {
      'question': 'What do you use to move the cursor on the',
      'options': [
        'Printer',
        'Mouse',
        'Scanner',
        'Speaker',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which of the following is an example of',
      'options': [
        'Microsoft Excel',
        'Windows 10',
        'Keyboard',
        'Google Docs',
      ],
      'correctAnswer': 2,
    },
    {
      'question': 'What is the purpose of a password?',
      'options': [
        'To make the computer faster',
        'To protect information',
        'To play games',
        'To open the internet',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which of the following is used to connect',
      'options': [
        'Monitor',
        'Modem/Wi-Fi',
        'Printer',
        'Keyboard',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which key is used to delete letters?',
      'options': [
        'Enter',
        'Shift',
        'Backspace',
        'Ctrl',
      ],
      'correctAnswer': 2,
    },
    {
      'question': 'What is a file?',
      'options': [
        'A computer game',
        'A type of hardware',
        'A collection of data',
        'A printer',
      ],
      'correctAnswer': 2,
    },
    {
      'question': 'Which of the following is an example of a',
      'options': [
        'Microsoft Word',
        'Google Chrome',
        'Windows',
        'Excel',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What does USB stand for?',
      'options': [
        'Universal Serial Bus',
        'United System Board',
        'Universal System Backup',
        'User Storage Box',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'Which of the following is used to scan',
      'options': [
        'Scanner',
        'Printer',
        'Monitor',
        'Mouse',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'Which part of the computer stores data',
      'options': [
        'RAM',
        'Hard Drive',
        'Monitor',
        'CPU Fan',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is the internet?',
      'options': [
        'A type of printer',
        'A global network of computers',
        'A computer game',
        'A keyboard system',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which program is used to type documents?',
      'options': [
        'Paint',
        'Microsoft Word',
        'Google Chrome',
        'Calculator',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which of the following is used for listening',
      'options': [
        'Monitor',
        'Speaker',
        'Printer',
        'Scanner',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What does “save” mean in a computer?',
      'options': [
        'Delete a file',
        'Store a file',
        'Print a file',
        'Close a file',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which one is a portable storage device?',
      'options': [
        'Monitor',
        'USB Flash Drive',
        'CPU',
        'Speaker',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which of the following is a search engine?',
      'options': [
        'Google',
        'Microsoft Word',
        'Windows',
        'PowerPoint',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is an email used for?',
      'options': [
        'Playing games',
        'Sending messages online',
        'Printing documents',
        'Watching movies',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which of the following is NOT hardware?',
      'options': [
        'Mouse',
        'Keyboard',
        'Windows 10',
        'Monitor',
      ],
      'correctAnswer': 2,
    },
    {
      'question': 'What does “log in” mean?',
      'options': [
        'Turn off the computer',
        'Enter a username and password',
        'Delete files',
        'Print documents',
      ],
      'correctAnswer': 1,
    },
  ];

  static const List<Map<String, dynamic>> _intermediatePool = [
    {
      'question': 'What is the function of the ALU in the CPU?',
      'options': [
        'Store data',
        'Perform calculations and logic operations',
        'Display output',
        'Manage files',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which component is responsible for',
      'options': [
        'RAM',
        'BIOS/UEFI',
        'GPU',
        'PSU',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What does SSD stand for?',
      'options': [
        'Solid State Drive',
        'Super Storage Disk',
        'System Storage Device',
        'Secondary Storage Drive',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'Which device converts digital signals to',
      'options': [
        'Router',
        'Modem',
        'Switch',
        'Hub',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is the main purpose of a GPU?',
      'options': [
        'Manage files',
        'Process graphics and images',
        'Store memory',
        'Control input devices',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which of the following is volatile memory?',
      'options': [
        'SSD',
        'HDD',
        'RAM',
        'Flash Drive',
      ],
      'correctAnswer': 2,
    },
    {
      'question': 'What does PSU stand for?',
      'options': [
        'Power Supply Unit',
        'Processing System Unit',
        'Primary Storage Unit',
        'Power System Utility',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is overclocking?',
      'options': [
        'Slowing down CPU',
        'Increasing CPU speed beyond standard',
        'Restarting the system',
        'Cooling the CPU',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which port is commonly used for',
      'options': [
        'HDMI',
        'USB',
        'Ethernet',
        'Audio Jack',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What does POST stand for?',
      'options': [
        'Power-On Self Test',
        'Process Operating System Test',
        'Program Output System Test',
        'Power Operating System Tool',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is the main function of an operating',
      'options': [
        'Play media',
        'Manage hardware and software',
        'Connect to internet',
        'Edit documents',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which of the following is NOT an operating',
      'options': [
        'Linux',
        'Windows',
        'macOS',
        'Microsoft Excel',
      ],
      'correctAnswer': 3,
    },
    {
      'question': 'What is open-source software?',
      'options': [
        'Paid software',
        'Software with accessible source code',
        'Hidden software',
        'Illegal software',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What does GUI stand for?',
      'options': [
        'General User Interface',
        'Graphical User Interface',
        'Global User Input',
        'Graphic Utility Interface',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which is a command-line operating',
      'options': [
        'MS-DOS',
        'Windows 11',
        'macOS',
        'Android',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is multitasking?',
      'options': [
        'Using one program',
        'Running multiple programs at once',
        'Turning off system',
        'Installing apps',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a device driver?',
      'options': [
        'A hardware component',
        'Software that controls hardware',
        'A storage device',
        'A network cable',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a file extension?',
      'options': [
        'File size',
        'File type identifier',
        'File location',
        'File owner',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which is an example of application',
      'options': [
        'Windows',
        'Linux',
        'Photoshop',
        'BIOS',
      ],
      'correctAnswer': 2,
    },
    {
      'question': 'What does “update” mean in software?',
      'options': [
        'Delete software',
        'Improve or fix software',
        'Break system',
        'Restart computer',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What does IP stand for?',
      'options': [
        'Internet Protocol',
        'Internal Process',
        'Input Port',
        'Integrated Program',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is a router used for?',
      'options': [
        'Print files',
        'Connect networks',
        'Store data',
        'Display images',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a LAN?',
      'options': [
        'Large Area Network',
        'Local Area Network',
        'Long Access Network',
        'Logical Area Network',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which device connects multiple',
      'options': [
        'Switch',
        'Printer',
        'Monitor',
        'Scanner',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is Wi-Fi?',
      'options': [
        'Wired connection',
        'Wireless network technology',
        'Storage device',
        'Software',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What does DNS do?',
      'options': [
        'Stores files',
        'Translates domain names to IP addresses',
        'Connects cables',
        'Displays websites',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a firewall?',
      'options': [
        'Physical wall',
        'Security system for networks',
        'Storage device',
        'CPU tool',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What does HTTP stand for?',
      'options': [
        'HyperText Transfer Protocol',
        'HighText Transfer Program',
        'Hyper Tool Transfer Protocol',
        'Hyper Transfer Text Program',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is bandwidth?',
      'options': [
        'Storage space',
        'Data transfer capacity',
        'CPU speed',
        'Screen size',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a MAC address?',
      'options': [
        'Software ID',
        'Unique hardware identifier',
        'Internet speed',
        'File name',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is malware?',
      'options': [
        'Safe software',
        'Harmful software',
        'Hardware tool',
        'Internet cable',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which is an example of malware?',
      'options': [
        'Antivirus',
        'Virus',
        'Firewall',
        'Backup',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is phishing?',
      'options': [
        'Fishing game',
        'Fake attempt to steal information',
        'Software update',
        'File transfer',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What does encryption do?',
      'options': [
        'Deletes data',
        'Secures data by encoding it',
        'Copies files',
        'Speeds up system',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a strong password?',
      'options': [
        '123456',
        'password',
        'Mix of letters, numbers, symbols',
        'Your name',
      ],
      'correctAnswer': 2,
    },
    {
      'question': 'What is two-factor authentication?',
      'options': [
        'One password',
        'Two-step verification',
        'No password',
        'Backup system',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is backup?',
      'options': [
        'Deleting files',
        'Copying data for safety',
        'Moving files',
        'Editing files',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is antivirus software?',
      'options': [
        'Game',
        'Protection against malware',
        'Storage tool',
        'Network cable',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is data privacy?',
      'options': [
        'Sharing everything',
        'Protecting personal information',
        'Deleting system',
        'Installing apps',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is ransomware?',
      'options': [
        'Free software',
        'Malware that demands payment',
        'Antivirus',
        'Hardware',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is cloud computing?',
      'options': [
        'Weather system',
        'Storing data online',
        'Local storage',
        'CPU process',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is virtualization?',
      'options': [
        'Physical computer',
        'Creating virtual machines',
        'Deleting OS',
        'Printing files',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a database?',
      'options': [
        'Game',
        'Organized collection of data',
        'Hardware',
        'Cable',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What does URL stand for?',
      'options': [
        'Uniform Resource Locator',
        'Universal Resource Link',
        'Unified Resource Line',
        'User Resource Locator',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is an algorithm?',
      'options': [
        'Random steps',
        'Step-by-step solution',
        'Hardware tool',
        'Storage device',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is debugging?',
      'options': [
        'Creating bugs',
        'Fixing errors in code',
        'Deleting files',
        'Installing apps',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a server?',
      'options': [
        'Personal computer',
        'Provides services/data to other computers',
        'Input device',
        'Output device',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a client in networking?',
      'options': [
        'Server',
        'User computer requesting service',
        'Cable',
        'Software',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is e-commerce?',
      'options': [
        'Buying and selling online',
        'Sending emails',
        'Programming',
        'Gaming',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is an ISP?',
      'options': [
        'Internet Service Provider',
        'Internal System Program',
        'Input Service Protocol',
        'Internet System Process',
      ],
      'correctAnswer': 0,
    },
  ];

  static const List<Map<String, dynamic>> _advancedPool = [
    {
      'question': 'What is pipelining in CPU architecture?',
      'options': [
        'Cooling process',
        'Executing multiple instructions in stages',
        'Storing data',
        'Power distribution',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'Which cache level is the fastest?',
      'options': [
        'L3',
        'L2',
        'L1',
        'RAM',
      ],
      'correctAnswer': 2,
    },
    {
      'question': 'What does RAID stand for?',
      'options': [
        'Redundant Array of Independent Disks',
        'Rapid Access Internal Drive',
        'Random Array Integrated Data',
        'Remote Access Input Disk',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is the function of a chipset?',
      'options': [
        'Cooling system',
        'Manage communication between',
        'Display graphics',
        'Store files',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a kernel in an OS?',
      'options': [
        'UI design',
        'Core of the operating system',
        'Software app',
        'Driver',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is hyperthreading?',
      'options': [
        'Slower processing',
        'Running multiple threads per core',
        'Deleting processes',
        'Memory allocation',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is bus width?',
      'options': [
        'Physical size of CPU',
        'Amount of data transferred at once',
        'Screen resolution',
        'Power usage',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is virtualization hardware support?',
      'options': [
        'GPU feature',
        'CPU support for virtual machines',
        'RAM type',
        'Storage type',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is ECC memory?',
      'options': [
        'Error-Correcting Code memory',
        'External Control Chip',
        'Extended Cache Circuit',
        'Energy Control Core',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is thermal throttling?',
      'options': [
        'Increasing speed',
        'Reducing performance to prevent overheating',
        'Overclocking',
        'Power saving',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is NUMA architecture?',
      'options': [
        'Uniform memory',
        'Non-uniform memory access',
        'Network protocol',
        'Storage type',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is DMA?',
      'options': [
        'Direct Memory Access',
        'Data Memory Allocation',
        'Disk Memory Access',
        'Digital Memory Array',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is a bottleneck in a system?',
      'options': [
        'Faster component',
        'Slowest part limiting performance',
        'Storage device',
        'CPU upgrade',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is firmware?',
      'options': [
        'Temporary memory',
        'Software embedded in hardware',
        'Application',
        'Network tool',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is overvolting?',
      'options': [
        'Reducing voltage',
        'Increasing voltage for performance',
        'Cooling system',
        'Storage method',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a deadlock?',
      'options': [
        'System shutdown',
        'Processes waiting indefinitely',
        'Fast processing',
        'Memory allocation',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is paging?',
      'options': [
        'Displaying pages',
        'Memory management technique',
        'Printing files',
        'File deletion',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is thrashing?',
      'options': [
        'Fast CPU',
        'Excessive paging slowing system',
        'Disk failure',
        'Network lag',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a process vs thread?',
      'options': [
        'Same thing',
        'Thread is smaller execution unit',
        'Process is smaller',
        'No difference',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a semaphore?',
      'options': [
        'Storage device',
        'Synchronization tool',
        'Programming language',
        'Network cable',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a shell?',
      'options': [
        'Hardware layer',
        'Interface to OS',
        'Memory unit',
        'CPU',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is containerization?',
      'options': [
        'Virtual machines only',
        'Lightweight app isolation',
        'Storage method',
        'Encryption',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is an API?',
      'options': [
        'App Program Interface',
        'Application Programming Interface',
        'Advanced Program Input',
        'App Processing Integration',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is recursion?',
      'options': [
        'Loop only',
        'Function calling itself',
        'Hardware function',
        'Storage system',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a compiler?',
      'options': [
        'Executes code line by line',
        'Converts code to machine language',
        'Stores data',
        'Runs OS',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is an interpreter?',
      'options': [
        'Translates code line by line',
        'Compiles whole program',
        'Hardware tool',
        'OS',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is garbage collection?',
      'options': [
        'File deletion',
        'Automatic memory management',
        'Storage cleanup',
        'Disk format',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is multithreading?',
      'options': [
        'One process',
        'Multiple threads execution',
        'Single task',
        'Shutdown system',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a runtime environment?',
      'options': [
        'Hardware',
        'Platform to execute programs',
        'Storage',
        'Network',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is dependency injection?',
      'options': [
        'Security feature',
        'Design pattern',
        'Network protocol',
        'Storage type',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is TCP vs UDP?',
      'options': [
        'Same',
        'TCP reliable, UDP faster',
        'UDP reliable',
        'TCP faster',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is subnetting?',
      'options': [
        'Expanding network',
        'Dividing network into smaller parts',
        'Connecting networks',
        'Routing',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is NAT?',
      'options': [
        'Network Address Translation',
        'Network Access Tool',
        'Node Allocation Table',
        'Network Adapter Type',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is DHCP?',
      'options': [
        'Assigns IP addresses automatically',
        'Secures network',
        'Routes packets',
        'Encrypts data',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is HTTPS?',
      'options': [
        'Secure HTTP',
        'Fast HTTP',
        'Local HTTP',
        'Public HTTP',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is packet switching?',
      'options': [
        'Whole data transfer',
        'Data sent in packets',
        'Storage',
        'Encryption',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is latency?',
      'options': [
        'Speed',
        'Delay in communication',
        'Storage',
        'Bandwidth',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is a VPN?',
      'options': [
        'Virtual Private Network',
        'Public Network',
        'Storage',
        'Protocol',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is port number?',
      'options': [
        'Hardware port',
        'Communication endpoint',
        'Cable',
        'IP',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is ARP?',
      'options': [
        'Resolves IP to MAC',
        'Encrypts data',
        'Routes packets',
        'Assigns IP',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is ICMP?',
      'options': [
        'Error reporting protocol',
        'Routing protocol',
        'Storage system',
        'Encryption',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is load balancing?',
      'options': [
        'Equal distribution of traffic',
        'Storage',
        'CPU task',
        'Security',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is CDN?',
      'options': [
        'Content Delivery Network',
        'Central Data Network',
        'Control Data Node',
        'Content Data Node',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is QoS?',
      'options': [
        'Network priority control',
        'Storage',
        'CPU speed',
        'Software',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is a proxy server?',
      'options': [
        'Client',
        'Intermediary server',
        'Storage',
        'Router',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is SQL injection?',
      'options': [
        'Hardware attack',
        'Code injection attack',
        'Network cable',
        'OS bug',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is XSS?',
      'options': [
        'Cross-Site Scripting',
        'Extra Secure System',
        'XML Security System',
        'Cross System Storage',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is brute force attack?',
      'options': [
        'Guessing passwords repeatedly',
        'Encryption',
        'Firewall',
        'Backup',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is hashing?',
      'options': [
        'Reversible encryption',
        'One-way transformation',
        'Storage',
        'Compression',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is salting?',
      'options': [
        'Cooking',
        'Adding random data to hash',
        'Encryption',
        'Backup',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is zero-day vulnerability?',
      'options': [
        'Known bug',
        'Unknown exploit',
        'Fixed bug',
        'Old bug',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is penetration testing?',
      'options': [
        'Hacking illegally',
        'Testing system security',
        'Installing software',
        'Monitoring',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is IDS?',
      'options': [
        'Intrusion Detection System',
        'Input Data System',
        'Internal Device Storage',
        'Internet Data Server',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is DDoS?',
      'options': [
        'Distributed attack flooding system',
        'Storage issue',
        'CPU bug',
        'OS crash',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is encryption vs hashing?',
      'options': [
        'Same',
        'Encryption reversible, hashing not',
        'Hashing reversible',
        'Encryption not secure',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is public key cryptography?',
      'options': [
        'One key',
        'Two keys system',
        'No key',
        'Password only',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is authentication?',
      'options': [
        'Access control',
        'Identity verification',
        'Encryption',
        'Storage',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is authorization?',
      'options': [
        'Identity check',
        'Permission granting',
        'Encryption',
        'Storage',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is social engineering?',
      'options': [
        'Programming',
        'Manipulating people',
        'Hardware',
        'Encryption',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is digital signature?',
      'options': [
        'Physical sign',
        'Electronic verification',
        'Storage',
        'Password',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is machine learning?',
      'options': [
        'Hardware',
        'Systems learning from data',
        'Storage',
        'Networking',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is AI?',
      'options': [
        'Artificial Intelligence',
        'Automatic Input',
        'Advanced Internet',
        'App Integration',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is Big Data?',
      'options': [
        'Small data',
        'Extremely large datasets',
        'Storage device',
        'CPU',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is blockchain?',
      'options': [
        'Database type',
        'Distributed ledger',
        'Network',
        'OS',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is IoT?',
      'options': [
        'Internet of Things',
        'Internal Online Tech',
        'Input Output Tool',
        'Internet Operator Tech',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is edge computing?',
      'options': [
        'Cloud only',
        'Processing near data source',
        'Storage',
        'Network cable',
      ],
      'correctAnswer': 1,
    },
    {
      'question': 'What is SaaS?',
      'options': [
        'Software as a Service',
        'Storage as a System',
        'Server as Software',
        'System as Service',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is PaaS?',
      'options': [
        'Platform as a Service',
        'Program as System',
        'Process as Service',
        'Platform Access System',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is IaaS?',
      'options': [
        'Infrastructure as a Service',
        'Internet as System',
        'Input as Service',
        'Internal Access Service',
      ],
      'correctAnswer': 0,
    },
    {
      'question': 'What is DevOps?',
      'options': [
        'Development + Operations',
        'Device Operations',
        'Data Operations',
        'Development Only',
      ],
      'correctAnswer': 0,
    },
  ];


  List<Map<String, dynamic>> _getQuestionsForStage(
    String difficulty,
    int stage,
  ) {
    List<Map<String, dynamic>> pool;
    int count;

    if (difficulty == 'Beginner') {
      pool = _beginnerPool;
      count = 10;
    } else if (difficulty == 'Intermediate') {
      pool = _intermediatePool;
      count = 15;
    } else {
      pool = _advancedPool;
      count = 20;
    }

    // Distribute questions across stages
    int startIndex = ((stage - 1) * count) % pool.length;
    List<Map<String, dynamic>> selected = [];
    for (int i = 0; i < count; i++) {
      selected.add(pool[(startIndex + i) % pool.length]);
    }
    
    return selected;
  }

  List<Map<String, dynamic>> _getExercises(String difficulty, int stage) {
    final allExercises = {
      'Beginner': [
        {'name': 'Jumping Jacks', 'duration': 30, 'reps': 20},
        {'name': 'Standing March', 'duration': 30, 'reps': 30},
        {'name': 'Arm Circles', 'duration': 30, 'reps': 15},
        {'name': 'Side Stretch', 'duration': 30, 'reps': 10},
      ],
      'Intermediate': [
        {'name': 'Push-ups', 'duration': 45, 'reps': 15},
        {'name': 'Squats', 'duration': 45, 'reps': 20},
        {'name': 'Lunges', 'duration': 45, 'reps': 12},
        {'name': 'Plank', 'duration': 45, 'reps': 30},
      ],
      'Advanced': [
        {'name': 'Burpees', 'duration': 60, 'reps': 10},
        {'name': 'Mountain Climbers', 'duration': 60, 'reps': 30},
        {'name': 'Jump Squats', 'duration': 60, 'reps': 15},
        {'name': 'High Knees', 'duration': 60, 'reps': 40},
      ],
    };
    return List<Map<String, dynamic>>.from(allExercises[difficulty] ?? []);
  }

  int _getDuration(String difficulty) {
    switch (difficulty) {
      case 'Beginner':
        return 120;
      case 'Intermediate':
        return 180;
      case 'Advanced':
        return 240;
      default:
        return 120;
    }
  }

  bool _isStageUnlocked(String difficulty, int stage, User user) {
    if (stage == 1) return true;
    String prevKey = '${difficulty}_${stage - 1}';
    return user.completedStages.contains(prevKey);
  }

  bool _isDifficultyUnlocked(String difficulty, User user) {
    if (difficulty == 'Beginner') return true;
    if (difficulty == 'Intermediate') {
      int beginnerCompleted = user.completedStages
          .where((s) => s.startsWith('Beginner'))
          .length;
      return beginnerCompleted >= 10;
    } else if (difficulty == 'Advanced') {
      int intermediateCompleted = user.completedStages
          .where((s) => s.startsWith('Intermediate'))
          .length;
      return intermediateCompleted >= 20;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final user = User.instance;
    final currentDifficulty = _difficulties.firstWhere(
      (d) => d['name'] == _selectedDifficulty,
    );
    final stagesCount = currentDifficulty['stages'] as int;
    final questionsCount = currentDifficulty['questions'] as int;

    return Scaffold(
      appBar: AppBar(title: const Text('Select Stage'), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Difficulty',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Row(
              children: _difficulties.map((diff) {
                bool isSelected = _selectedDifficulty == diff['name'];
                bool isUnlocked = _isDifficultyUnlocked(diff['name'], user);
                int stages = diff['stages'] as int;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: isUnlocked
                          ? () => setState(
                              () => _selectedDifficulty = diff['name'],
                            )
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? LinearGradient(
                                  colors: [
                                    diff['color'],
                                    diff['color'].withValues(alpha: 0.7),
                                  ],
                                )
                              : null,
                          color: isSelected
                              ? null
                              : (isUnlocked
                                    ? const Color(0xFF1A1F3A)
                                    : Colors.grey.withValues(alpha: 0.5)),
                          borderRadius: BorderRadius.circular(12),
                          border: !isSelected && isUnlocked
                              ? Border.all(color: diff['color'])
                              : null,
                        ),
                        child: Column(
                          children: [
                            Icon(
                              diff['icon'],
                              color: isUnlocked ? diff['color'] : Colors.grey,
                              size: 24,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              diff['name'],
                              style: TextStyle(
                                color: isUnlocked ? Colors.white : Colors.grey,
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            Text(
                              '$stages stages',
                              style: TextStyle(
                                color: isUnlocked
                                    ? Colors.white70
                                    : Colors.grey,
                                fontSize: 9,
                              ),
                            ),
                            if (!isUnlocked)
                              const Icon(
                                Icons.lock,
                                color: Colors.grey,
                                size: 12,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1A1F3A), Color(0xFF2A2F4A)],
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events, color: Color(0xFF00D9FF)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Completed: ${user.completedStages.where((s) => s.startsWith(_selectedDifficulty)).length}/$stagesCount stages',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '$questionsCount questions per stage • Total Score: ${user.totalScore}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Select Stage (1-$stagesCount)',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                childAspectRatio: 1,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: stagesCount,
              itemBuilder: (context, index) {
                int stage = index + 1;
                bool isUnlocked = _isStageUnlocked(
                  _selectedDifficulty,
                  stage,
                  user,
                );
                bool isCompleted = user.completedStages.contains(
                  '${_selectedDifficulty}_$stage',
                );
                return GestureDetector(
                  onTap: isUnlocked
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => GameScreen(
                                level: _selectedDifficulty,
                                stage: stage,
                                exercises: _getExercises(
                                  _selectedDifficulty,
                                  stage,
                                ),
                                duration: _getDuration(_selectedDifficulty),
                                questions: _getQuestionsForStage(
                                  _selectedDifficulty,
                                  stage,
                                ),
                              ),
                            ),
                          );
                        }
                      : null,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: isCompleted
                          ? const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Colors.green, Colors.green],
                            )
                          : (isUnlocked
                                ? const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF00D9FF),
                                      Color(0xFFFF006E),
                                    ],
                                  )
                                : null),
                      color: !isUnlocked && !isCompleted
                          ? Colors.grey.withValues(alpha: 0.3)
                          : null,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: isCompleted
                          ? const Icon(Icons.check, color: Colors.white)
                          : (isUnlocked
                                ? Text(
                                    '$stage',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  )
                                : const Icon(
                                    Icons.lock,
                                    color: Colors.grey,
                                    size: 20,
                                  )),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            if (_selectedDifficulty == 'Beginner')
              Text(
                'Complete all 10 stages to unlock Intermediate!',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.grey),
              )
            else if (_selectedDifficulty == 'Intermediate')
              Text(
                'Complete all 20 stages to unlock Advanced!',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.grey),
              )
            else
              Text(
                'You have reached the highest difficulty!',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }
}
