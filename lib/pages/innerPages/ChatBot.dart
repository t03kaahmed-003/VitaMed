import 'dart:io';
import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:image_picker/image_picker.dart';

class ChatBot extends StatefulWidget {
  const ChatBot({super.key});

  @override
  State<ChatBot> createState() => _ChatBotState();
}

class _ChatBotState extends State<ChatBot> {
  final Gemini gemini = Gemini.instance;

  late List<ChatMessage> messages;
  ChatUser currentUser = ChatUser(id: "0", firstName: "rodan");
  ChatUser geminiUser = ChatUser(
    id: "1",
    firstName: "HealthBot", 
  );

  ChatMedia? attachedMedia;

  @override
  void initState() {
    super.initState();
    messages = [
      ChatMessage(
        user: geminiUser,
        createdAt: DateTime.now(),
        text:
            "مرحبًا! أنا هنا لمساعدتك في استفساراتك الطبية والصحية. يمكنك سؤالي عن الأدوية، الأعراض ، النصائح الصحية، والمزيد! \n\nHello! I'm here to assist you with medical and health-related inquiries. You can ask me about medicines, symptoms, health tips, and more!",
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildUI(),
    );
  }

  Widget _buildUI() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Expanded(
            child: DashChat(
              inputOptions: InputOptions(
                trailing: [
                  IconButton(
                    onPressed: _pickMedia,
                    icon: const Icon(Icons.image),
                  ),
                ],
                inputDecoration: InputDecoration(
                  labelText: "Enter your medical query",
                  filled: true,
                  fillColor: Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(
                      color: Color(0xFF1E2A5E),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(
                      color: Color(0xFF1E2A5E),
                      width: 2.0,
                    ),
                  ),
                ),
              ),
              messageOptions: MessageOptions(
                currentUserContainerColor:Color.fromARGB(255, 60, 82, 169),
                containerColor: const Color.fromARGB(255, 226, 215, 215),
                textColor: Colors.black,
              ),
              currentUser: currentUser,
              onSend: _sendMessage,
              messages: messages,
            ),
          ),
          if (attachedMedia != null) _buildImagePreview(),
        ],
      ),
    );
  }

  void _sendMessage(ChatMessage chatMessage) {
    setState(() {
      if (attachedMedia != null) {
        chatMessage.medias = [attachedMedia!];
        attachedMedia = null;
      }
      messages = [chatMessage, ...messages];
    });

    String question = chatMessage.text.toLowerCase();
    List<String> healthKeywords = [
  // General Health & Medicine
  "medicine", "medications", "drug", "pharmaceutical", "symptom", "symptoms", 
  "disease", "illness", "condition", "disorder", "treatment", "therapy", 
  "diagnosis", "recovery", "side effects", "cure", "prevention", "prognosis",
  
  // Healthcare & Professionals  
  "doctor", "nurse", "physician", "specialist", "surgeon", "therapist", "dermatologist", 
  "cardiologist", "psychiatrist", "psychologist", "nutritionist", "dietitian", "physiotherapist", 
  "pharmacist", "hospital", "clinic", "emergency", "first aid", "medical center", "primary care",
  
  // Medical Procedures  
  "surgery", "operation", "X-ray", "MRI", "CT scan", "ultrasound", "biopsy", 
  "chemotherapy", "radiation", "vaccination", "immunization", "blood test", "IV therapy",
  
  // Common Diseases & Conditions  
  "infection", "flu", "cold", "virus", "bacteria", "cancer", "diabetes", "heart disease", 
  "stroke", "hypertension", "blood pressure", "cholesterol", "anemia", "allergy", "asthma", 
  "arthritis", "osteoporosis", "mental health", "depression","headache", "anxiety", "migraine", 
  "epilepsy", "Parkinson's", "Alzheimer’s", "thyroid", "kidney disease", "liver disease",
  
  // Body Systems & Organs  
  "immune system", "respiratory system", "digestive system", "nervous system", "endocrine system", 
  "circulatory system", "skeletal system", "muscular system", "brain", "heart", "lungs", 
  "liver", "kidneys", "stomach", "intestines", "pancreas", "thyroid", "skin", "bones", "joints",
  
  // Nutrition & Wellness  
  "nutrition", "diet", "healthy eating", "calories", "protein", "vitamins", "minerals", 
  "hydration", "exercise", "fitness", "weight loss", "weight gain", "obesity", "metabolism", 
  "gut health", "detox", "fasting", "herbal medicine", "alternative medicine",
  
  // Skin & Personal Care  
  "skin care", "dermatology", "eczema", "psoriasis", "acne", "rash", "hair loss", 
  "anti-aging", "hydration", "moisturizer", "sun protection", "SPF", "sunscreen",
  
  // Arabic Health Keywords  
  "علاج", "دواء", "أدوية", "طب", "تشخيص", "مستشفى", "عيادة", "طبيب", "ممرضة", 
  "صيدلية", "جراحة", "عملية", "أشعة", "تحليل دم", "فحص طبي", "ألم", "عدوى", "فيروس", 
  "بكتيريا", "التهاب", "أعراض", "مرض", "حالة طبية", "الوقاية", "مناعة", "ضغط الدم", 
  "سكري", "قلب", "سرطان", "حساسية", "كوليسترول", "جهاز المناعة", "الجهاز التنفسي", 
  "الجهاز الهضمي", "الصحة النفسية", "الإسعافات الأولية", "طوارئ", "التغذية", "حمية", 
  "طعام صحي", "فيتامينات", "مكملات غذائية", "تمارين رياضية", "وزن", "كريم","حرق الدهون", 
  "عناية بالبشرة", "طب بديل", "علاج بالأعشاب","ايهما افضل","صداع","ايعاء","جرح","برد", "ترطيب", "واقي شمس"
];


    bool isHealthRelated = healthKeywords.any((word) => question.contains(word));
    
    if (!isHealthRelated) {
      ChatMessage rejectionMessage = ChatMessage(
        user: geminiUser,
        createdAt: DateTime.now(),
        text: "أنا آسف، لا يمكنني الرد إلا على الأسئلة الطبية والصحية فقط. 💙\nI'm sorry, I can only respond to health-related questions. 💙",
      );
      setState(() {
        messages = [rejectionMessage, ...messages];
      });
      return;
    }
    
    try {
      String systemPrompt = """
      أنت مساعد طبي مدرب على تقديم معلومات صحية فقط. 
      لا ترد على أي أسئلة غير طبية. 
      ركز على الأدوية، الأعراض، النصائح الصحية، التغذية، الأمراض، والإجراءات الطبية.
      
      You are a medical assistant trained to provide only health-related information. 
      Do not respond to non-medical questions. 
      Focus on medications, symptoms, health advice, nutrition, diseases, and medical procedures.
      """;
      
      gemini.streamGenerateContent("$systemPrompt\n\nUser: $question").listen((event) {
        String response = event.content?.parts?.fold("", (previous, current) => "$previous ${current.text}") ?? "";
        if (response.trim().isEmpty) {
          response = "أنا آسف، لا يمكنني الرد إلا على الأسئلة الطبية والصحية فقط. 💙\nI'm sorry, I can only respond to health-related questions. 💙";
        }
        
        ChatMessage message = ChatMessage(
          user: geminiUser,
          createdAt: DateTime.now(),
          text: response,
        );
        
        setState(() {
          messages = [message, ...messages];
        });
      });
    } catch (e) {
      print(e);
    }
  }

  Widget _buildImagePreview() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      color:  Color.fromARGB(255, 144, 142, 142),
      child: Row(
        children: [
          Image.file(
            File(attachedMedia!.url),
            width: 50,
            height: 50,
            fit: BoxFit.cover,
          ),
          const SizedBox(width: 8.0),
          const Expanded(
            child: Text("Add a caption in the text box."),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              setState(() {
                attachedMedia = null;
              });
            },
          ),
        ],
      ),
    );
  }

  void _pickMedia() async {
    ImagePicker picker = ImagePicker();
    XFile? file = await picker.pickImage(source: ImageSource.gallery);

    if (file != null) {
      setState(() {
        attachedMedia = ChatMedia(
          url: file.path,
          fileName: "",
          type: MediaType.image,
        );
      });
    }
  }
}