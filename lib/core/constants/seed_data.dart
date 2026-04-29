/// Curated list of professors and their courses for Maqsut Narikbayev University.
/// This is the single source of truth used to seed Firestore on first launch.
const String kSeedUniversity = 'Maqsut Narikbayev University';

const List<({String name, String department, List<String> courses})> kSeedProfessors = [
  (
    name: 'Absattar Yerdaulet',
    department: 'Mobile & AI',
    courses: ['Generative AI', 'Mobile Development I', 'Mobile Development II'],
  ),
  (
    name: 'Absattar Botagoz',
    department: 'Computer Science',
    courses: [
      'Algorithms and Data Structures',
      'Web Development I',
      'Networks & Security',
      'Digital Transformation',
    ],
  ),
  (
    name: 'Absattar Assel',
    department: 'Law & Policy',
    courses: ['Basics of IT Law'],
  ),
  (
    name: 'Ikram Magzhan',
    department: 'Data Science & AI',
    courses: ['Generative AI', 'Data Analysis 2'],
  ),
  (
    name: 'Tumgoyev Yussup',
    department: 'Data Science',
    courses: ['Data Analysis'],
  ),
  (
    name: 'Duman Adilet',
    department: 'Computer Science',
    courses: ['Introduction to Programming'],
  ),
  (
    name: 'Kadyr Yelzhas',
    department: 'AI & Machine Learning',
    courses: ['Machine Learning'],
  ),
];
