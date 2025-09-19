const OpenAI = require('openai');

const openai = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY
});

// Story length configurations
const lengthConfigs = {
  'Short': { words: '150-300', paragraphs: '2-3' },
  'Medium': { words: '400-700', paragraphs: '4-6' },
  'Long': { words: '800-1200', paragraphs: '7-10' }
};

// Generate story using OpenAI
const generateStory = async (topic, length, customPrompt = '') => {
  try {
    const config = lengthConfigs[length];
    
    let prompt = `Write a ${length.toLowerCase()} ${topic.toLowerCase()} story.`;
    
    if (customPrompt) {
      prompt += ` Additional requirements: ${customPrompt}`;
    }
    
    prompt += ` The story should be ${config.words} words long and have ${config.paragraphs} paragraphs. `;
    prompt += `Make it engaging, well-structured, and appropriate for all audiences. `;
    prompt += `Include a compelling title. Format the response as JSON with "title" and "content" fields.`;
    
    const completion = await openai.chat.completions.create({
      model: "gpt-3.5-turbo",
      messages: [
        {
          role: "system",
          content: "You are a creative storyteller who writes engaging, family-friendly stories. Always respond with valid JSON containing 'title' and 'content' fields."
        },
        {
          role: "user",
          content: prompt
        }
      ],
      max_tokens: length === 'Long' ? 2000 : length === 'Medium' ? 1200 : 800,
      temperature: 0.8
    });
    
    const response = completion.choices[0].message.content;
    
    try {
      // Try to parse as JSON first
      const parsed = JSON.parse(response);
      if (parsed.title && parsed.content) {
        return parsed;
      }
    } catch (parseError) {
      // If JSON parsing fails, extract title and content manually
      console.log('JSON parsing failed, extracting manually');
    }
    
    // Fallback: extract title and content manually
    const lines = response.split('\n').filter(line => line.trim());
    const title = lines[0].replace(/^(Title:|"title":|Title\s*:)/i, '').trim().replace(/^["']|["']$/g, '');
    const content = lines.slice(1).join('\n').replace(/^(Content:|"content":|Story\s*:)/i, '').trim();
    
    return {
      title: title || `A ${topic} Story`,
      content: content || response
    };
    
  } catch (error) {
    console.error('AI story generation error:', error);
    
    // Fallback story generation
    return generateFallbackStory(topic, length);
  }
};

// Fallback story generation when AI service fails
const generateFallbackStory = (topic, length) => {
  const fallbackStories = {
    'Adventure': {
      title: 'The Hidden Treasure',
      content: 'In a small coastal town, young Alex discovered an old map in their grandmother\'s attic. The map showed the location of a hidden treasure on a nearby island. With courage and determination, Alex set sail on a small boat, facing storms and challenges along the way. After hours of searching, they found the treasure chest buried beneath an ancient oak tree. Inside was not gold or jewels, but something far more valuable - old letters from their grandfather, sharing stories of his own adventures and the true treasure of family memories.'
    },
    'Mystery': {
      title: 'The Case of the Missing Books',
      content: 'The town library was in chaos. Every morning, the librarian Mrs. Chen would find that several books had mysteriously disappeared overnight. Detective Sarah was called to investigate this peculiar case. She noticed that only adventure and mystery books were missing, and there were small muddy footprints leading to the children\'s section. Following the clues, Sarah discovered that a lonely child had been "borrowing" books to read under the old bridge, too shy to get a library card. The mystery was solved with kindness, and the child became the library\'s most enthusiastic member.'
    },
    'Fantasy': {
      title: 'The Magic Garden',
      content: 'Emma discovered that her grandmother\'s garden was no ordinary place. Each flower had magical properties - roses that could heal wounds, sunflowers that granted wishes, and daisies that revealed the truth. When the neighboring village fell under a dark spell, Emma knew she had to help. Using the wisdom her grandmother had taught her and the power of the magical flowers, she created a potion that broke the spell and restored joy to the land. The garden\'s magic was strongest when used to help others.'
    }
  };
  
  const fallback = fallbackStories[topic] || fallbackStories['Adventure'];
  
  // Adjust content length based on requested length
  if (length === 'Short') {
    const sentences = fallback.content.split('. ');
    fallback.content = sentences.slice(0, 3).join('. ') + '.';
  } else if (length === 'Long') {
    fallback.content += ' The experience taught valuable lessons about courage, friendship, and the importance of helping others in times of need.';
  }
  
  return fallback;
};

// Continue/extend an existing story
const continueStory = async (existingContent, topic, additionalLength = 'Medium') => {
  try {
    const prompt = `Continue this ${topic.toLowerCase()} story with ${additionalLength.toLowerCase()} additional content. 
    
    Existing story: "${existingContent}"
    
    Add a compelling continuation that maintains the same tone and style. The continuation should be engaging and move the story forward naturally.`;
    
    const completion = await openai.chat.completions.create({
      model: "gpt-3.5-turbo",
      messages: [
        {
          role: "system",
          content: "You are a creative storyteller who continues stories seamlessly while maintaining consistency in tone and style."
        },
        {
          role: "user",
          content: prompt
        }
      ],
      max_tokens: 800,
      temperature: 0.7
    });
    
    return completion.choices[0].message.content.trim();
    
  } catch (error) {
    console.error('Story continuation error:', error);
    return "The adventure continued with new challenges and discoveries that would change everything...";
  }
};

module.exports = {
  generateStory,
  continueStory
};