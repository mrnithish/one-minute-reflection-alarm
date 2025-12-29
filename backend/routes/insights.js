const express = require('express');
const { authenticateToken } = require('../middleware/auth');
const Reflection = require('../models/Reflection');

const router = express.Router();

router.use(authenticateToken);

// Weekly insights
router.get('/weekly', async (req, res) => {
  try {
    const { week_start } = req.query; // ISO date string
    const startDate = week_start ? new Date(week_start) : getWeekStart(new Date());
    const endDate = new Date(startDate);
    endDate.setDate(endDate.getDate() + 7);

    // Get reflections for the week
    const reflections = await Reflection.find({
      user_id: req.userId,
      created_at: {
        $gte: startDate,
        $lt: endDate,
      },
    }).sort({ created_at: 1 });

    // Calculate insights
    const total_reflections = reflections.length;
    const total_words = reflections.reduce((sum, r) => sum + (r.word_count || 0), 0);
    const avg_response_length = total_reflections > 0 ? Math.round(total_words / total_reflections) : 0;

    // Extract themes (simple keyword extraction)
    const allThemes = reflections.flatMap(r => r.themes || []);
    const themeCounts = {};
    allThemes.forEach(theme => {
      themeCounts[theme] = (themeCounts[theme] || 0) + 1;
    });

    // Get top themes
    const top_themes = Object.entries(themeCounts)
      .sort((a, b) => b[1] - a[1])
      .slice(0, 5)
      .map(([theme, count]) => ({ theme, count }));

    // Word frequency analysis (simple)
    const allText = reflections.map(r => r.response_text.toLowerCase()).join(' ');
    const words = allText
      .replace(/[^\w\s]/g, ' ')
      .split(/\s+/)
      .filter(word => word.length > 3); // Filter short words

    const wordFreq = {};
    words.forEach(word => {
      wordFreq[word] = (wordFreq[word] || 0) + 1;
    });

    const top_words = Object.entries(wordFreq)
      .sort((a, b) => b[1] - a[1])
      .slice(0, 10)
      .map(([word, count]) => ({ word, count }));

    // Longest and shortest responses
    const sortedByLength = [...reflections].sort((a, b) => (b.word_count || 0) - (a.word_count || 0));
    const longest = sortedByLength[0] ? {
      prompt: sortedByLength[0].prompt,
      word_count: sortedByLength[0].word_count,
      date: sortedByLength[0].created_at,
    } : null;
    const shortest = sortedByLength.length > 0 ? {
      prompt: sortedByLength[sortedByLength.length - 1].prompt,
      word_count: sortedByLength[sortedByLength.length - 1].word_count,
      date: sortedByLength[sortedByLength.length - 1].created_at,
    } : null;

    res.json({
      week_start: startDate.toISOString(),
      week_end: endDate.toISOString(),
      total_reflections,
      avg_response_length,
      total_words,
      top_themes,
      top_words,
      longest_response: longest,
      shortest_response: shortest,
      reflections: reflections.map(r => ({
        id: r._id,
        prompt: r.prompt,
        word_count: r.word_count,
        created_at: r.created_at,
      })),
    });
  } catch (error) {
    console.error('Weekly insights error:', error);
    res.status(500).json({ error: 'Failed to generate insights' });
  }
});

// Monthly summary
router.get('/monthly', async (req, res) => {
  try {
    const { month, year } = req.query;
    const startDate = month && year 
      ? new Date(year, month - 1, 1)
      : new Date(new Date().getFullYear(), new Date().getMonth(), 1);
    const endDate = new Date(startDate);
    endDate.setMonth(endDate.getMonth() + 1);

    const reflections = await Reflection.find({
      user_id: req.userId,
      created_at: {
        $gte: startDate,
        $lt: endDate,
      },
    });

    const total_reflections = reflections.length;
    const total_words = reflections.reduce((sum, r) => sum + (r.word_count || 0), 0);
    const avg_response_length = total_reflections > 0 ? Math.round(total_words / total_reflections) : 0;

    // Weekly breakdown
    const weeks = [];
    let currentWeekStart = new Date(startDate);
    while (currentWeekStart < endDate) {
      const weekEnd = new Date(currentWeekStart);
      weekEnd.setDate(weekEnd.getDate() + 7);
      if (weekEnd > endDate) weekEnd.setTime(endDate.getTime());

      const weekReflections = reflections.filter(r => 
        r.created_at >= currentWeekStart && r.created_at < weekEnd
      );

      weeks.push({
        week_start: currentWeekStart.toISOString(),
        week_end: weekEnd.toISOString(),
        count: weekReflections.length,
      });

      currentWeekStart = new Date(weekEnd);
    }

    res.json({
      month: startDate.getMonth() + 1,
      year: startDate.getFullYear(),
      total_reflections,
      avg_response_length,
      total_words,
      weekly_breakdown: weeks,
    });
  } catch (error) {
    console.error('Monthly insights error:', error);
    res.status(500).json({ error: 'Failed to generate monthly insights' });
  }
});

// Helper function to get week start (Monday)
function getWeekStart(date) {
  const d = new Date(date);
  const day = d.getDay();
  const diff = d.getDate() - day + (day === 0 ? -6 : 1); // Adjust when day is Sunday
  return new Date(d.setDate(diff));
}

module.exports = router;


