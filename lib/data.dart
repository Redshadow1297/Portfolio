/// All portfolio content lives here. Edit this file only to update the site.

class Profile {
  final String name;
  final String title;
  final String intro;
  final String location;
  final String email;
  final String phone; // keep '' to hide the phone button
  final String github;
  final String linkedin;
  final String about;
  final String resumeUrl;

  const Profile({
    required this.name,
    required this.title,
    required this.intro,
    required this.location,
    required this.email,
    required this.phone,
    required this.github,
    required this.linkedin,
    required this.about,
    required this.resumeUrl
  });
}

const kProfile = Profile(
  name: 'Amol Shinde',
  title: 'Flutter Developer',
  intro:
      'I build Flutter apps for Android, iOS and Web, from REST API '
      'integration to GPS tracking and offline storage.',
  location: 'Pune, Maharashtra',
  email: 'amol.d.shinde01@gmail.com',
  phone: '+919730028611',
  github: 'https://github.com/Redshadow1297',
  linkedin: 'https://www.linkedin.com/in/amol-shinde-982570353/',
  resumeUrl:'https://drive.google.com/uc?export=download&id=1he3__GFbIAa-mMpq4NbHcoPQ-2R6-hyO',
  about:
      'I am a Flutter developer with over a year of experience building '
      'business apps used by real teams: attendance and leave management, '
      'meeting room booking, QR-based security patrolling and a wedding '
      'planner. I work with BLoC and Provider for state, Dio for APIs, and '
      'Firebase and SQLite for data. I like clean screens, predictable '
      'state and code that the next developer can read.',
);

/// Set to true after you copy your resume to `web/resume.pdf`.
// const bool kHasResumePdf = false;

class SkillGroup {
  final String title;
  final List<String> items;
  const SkillGroup(this.title, this.items);
}

const kSkills = <SkillGroup>[
  SkillGroup('Mobile and web', ['Flutter', 'Dart', 'Android', 'iOS', 'Flutter Web']),
  SkillGroup('State management', ['BLoC', 'Provider']),
  SkillGroup('Backend and data', ['REST APIs', 'JSON', 'Dio', 'Firebase', 'SQLite', 'SQL', 'Microsoft Graph API']),
  SkillGroup('Tools', ['Git', 'GitHub', 'Debugging', 'Performance optimization']),
  SkillGroup('Languages', ['Dart', 'Java', 'SQL']),
];

class Experience {
  final String role;
  final String company;
  final String period;
  final List<String> points;
  const Experience(this.role, this.company, this.period, this.points);
}

const kExperience = <Experience>[
  Experience(
    'Flutter Developer',
    'Maven Tech Services Pvt. Ltd., Pune',
    'March 2025 to present',
    [
      'Building a Wedding Planner app for Web, Android and iOS.',
      'Built an employee attendance app with punch in/out, GPS route tracking and distance, and offline data in SQLite.',
      'Built Leave and Attendance modules with BLoC: application status, apply, and approval screens.',
      'Built a meeting room booking app using Microsoft Graph API.',
      'Built a security patrolling app with QR checkpoints, route-wise visit reports and PDF export.',
      'Integrated REST APIs with Dio, authentication and Firebase services.',
    ],
  ),
];

class Project {
  final String name;
  final String description;
  final List<String> stack;
  final String? link; // add a GitHub or live URL to show a link
  const Project(this.name, this.description, this.stack, {this.link});
}

const kProjects = <Project>[
  Project(
    'Wedding Planner',
    'One app for planning a wedding on Web, Android and iOS, with ceremonies, guests and RSVP tracking.',
    ['Flutter', 'Dart', 'REST API', 'Dio'],
  ),
  Project(
    'Employee attendance with GPS',
    'Punch in and out from a dashboard, then see the day\'s route and distance on a map. Works with local storage when the network is poor.',
    ['Flutter', 'GPS', 'Maps', 'SQLite'],
  ),
  Project(
    'Leave and attendance hub',
    'A single screen for applying, tracking status and approving leave or attendance regularization.',
    ['Flutter', 'BLoC', 'REST API'],
  ),
  Project(
    'Security patrolling',
    'Guards scan QR codes at checkpoints along assigned routes. Admins create routes and download day-wise visit reports as PDF.',
    ['Flutter', 'QR', 'PDF', 'Dio'],
  ),

];

class Education {
  final String degree;
  final String school;
  final String period;
  const Education(this.degree, this.school, this.period);
}

const kEducation = <Education>[
  Education(
    'B.Tech, Computer Science and Engineering',
    'Dr. Babasaheb Ambedkar Technological University',
    '2017 to 2021',
  ),
  Education('Diploma in Information Technology', 'Institute Of Civil and Rural Engineering, Gargoti', '2014 to 2017'),
];
