import javax.swing.*;
import java.awt.*;
import java.awt.event.*;
import java.io.*;
import java.util.HashSet;
import java.util.Random;
import java.util.Set;

public class NumberGuessingGameAdvanced extends JFrame {
    private int targetNumber;
    private int attemptsLeft;
    private int cluesLeft;
    private int timeLeft;
    private int maxRange;
    private int level;
    private int streak;
    private int highScore;
    private final int BASE_ATTEMPTS = 7;
    private final int BASE_CLUES = 5;
    private final int BASE_TIME = 50; // 50 seconds

    private JTextField guessField;
    private JButton guessButton;
    private JButton restartButton;
    private JButton peekButton;
    private JButton timeFreezeButton;
    private JButton fiftyFiftyButton;
    private JLabel messageLabel;
    private JLabel attemptsLabel;
    private JLabel cluesLabel;
    private JLabel timerLabel;
    private JLabel levelLabel;
    private JLabel streakLabel;
    private JLabel highScoreLabel;

    private Timer timer;
    private Set<Integer> guessedNumbers;
    private boolean darkMode = false;

    // Helper Methods (defined first to avoid compilation errors)
    private void addHoverEffect(JButton button, Color hoverColor) {
        Color originalColor = button.getBackground();
        button.addMouseListener(new MouseAdapter() {
            public void mouseEntered(MouseEvent evt) {
                button.setBackground(hoverColor);
            }
            public void mouseExited(MouseEvent evt) {
                button.setBackground(originalColor);
            }
        });
    }

    private void stylePowerUpButton(JButton button, Color bgColor) {
        button.setFont(new Font("Arial", Font.BOLD, 14));
        button.setBackground(bgColor);
        button.setForeground(Color.WHITE);
        addHoverEffect(button, bgColor.brighter());
    }

    private void toggleDarkMode() {
        darkMode = !darkMode;
        Color bg = darkMode ? Color.DARK_GRAY : Color.decode("#A7C1A8");
        Color text = darkMode ? Color.WHITE : new Color(20, 30, 30);
        getContentPane().setBackground(bg);
        for (Component c : getContentPane().getComponents()) {
            if (c instanceof JLabel) ((JLabel) c).setForeground(text);
        }
        repaint();
    }

    private void loadHighScore() {
        try (BufferedReader reader = new BufferedReader(new FileReader("highscore.txt"))) {
            highScore = Integer.parseInt(reader.readLine());
        } catch (Exception e) {
            highScore = 0;
        }
    }

    private void saveHighScore() {
        if (level > highScore) {
            highScore = level;
            try (BufferedWriter writer = new BufferedWriter(new FileWriter("highscore.txt"))) {
                writer.write(String.valueOf(highScore));
            } catch (Exception e) {
                e.printStackTrace();
            }
            highScoreLabel.setText("High Score: " + highScore);
        }
    }

    private void updateStreak(boolean won) {
        if (won) {
            streak++;
            if (streak % 3 == 0) {
                timeLeft += 5;
                messageLabel.setText(messageLabel.getText() + " +5s streak bonus!");
            }
        } else {
            streak = 0;
        }
        streakLabel.setText("Streak: " + streak);
    }

    private boolean isBossLevel() {
        return level >= 5;
    }

    private void setupBossLevel() {
        attemptsLeft = 1;
        cluesLeft = 0;
        timeLeft = 10;
        messageLabel.setText("⚔️ BOSS LEVEL! 1 attempt, 10s, no clues!");
    }

    // Power-Ups
    private void usePeek() {
        if (cluesLeft >= 2) {
            cluesLeft -= 2;
            String firstDigit = String.valueOf(targetNumber).substring(0, 1);
            messageLabel.setText("Peek: First digit is " + firstDigit + "!");
            cluesLabel.setText("Clues left: " + cluesLeft);
        } else {
            messageLabel.setText("Not enough clues for Peek!");
        }
    }

    private void useTimeFreeze() {
        if (cluesLeft >= 1) {
            cluesLeft--;
            timeLeft += 5;
            messageLabel.setText("Time frozen +5s!");
            cluesLabel.setText("Clues left: " + cluesLeft);
            timerLabel.setText("Time left: " + timeLeft + " s");
        } else {
            messageLabel.setText("Not enough clues for Time Freeze!");
        }
    }

    private void useFiftyFifty() {
        if (cluesLeft >= 3) {
            cluesLeft -= 3;
            int lowerBound = Math.max(1, targetNumber - 50);
            int upperBound = Math.min(maxRange, targetNumber + 50);
            messageLabel.setText("50/50: Number is between " + lowerBound + " and " + upperBound + "!");
            cluesLabel.setText("Clues left: " + cluesLeft);
        } else {
            messageLabel.setText("Not enough clues for 50/50!");
        }
    }

    // Core Game Logic
    private void startNewGame() {
        Random rand = new Random();
        level++;
        maxRange = switch (level) {
            case 1 -> 100;
            case 2 -> 500;
            case 3 -> 1000;
            default -> 2000;
        };
        targetNumber = rand.nextInt(maxRange) + 1;

        if (isBossLevel()) {
            setupBossLevel();
        } else {
            attemptsLeft = Math.max(BASE_ATTEMPTS - (level - 1), 4);
            cluesLeft = Math.max(BASE_CLUES - (level - 1), 3);
            timeLeft = BASE_TIME;
        }

        guessedNumbers = new HashSet<>();

        guessButton.setEnabled(true);
        guessField.setEnabled(true);
        restartButton.setEnabled(false);
        peekButton.setEnabled(true);
        timeFreezeButton.setEnabled(true);
        fiftyFiftyButton.setEnabled(true);

        levelLabel.setText("Level: " + level);
        messageLabel.setText("New level! Range: 1–" + maxRange);
        attemptsLabel.setText("Attempts left: " + attemptsLeft);
        cluesLabel.setText("Clues left: " + cluesLeft);
        timerLabel.setText("Time left: " + timeLeft + " s");
        guessField.setText("");
        timerLabel.setForeground(Color.RED);

        if (timer != null && timer.isRunning()) {
            timer.stop();
        }

        timer = new Timer(1000, e -> updateTimer());
        timer.start();
    }

    private void updateTimer() {
        timeLeft--;
        if (timeLeft <= 10) {
            timerLabel.setForeground(Color.RED);
        }
        timerLabel.setText("Time left: " + timeLeft + " s");

        if (timeLeft <= 0) {
            timer.stop();
            messageLabel.setText("⏰ Time's up! The number was " + targetNumber + ".");
            showEndDialog(false);
            disableGame();
        }
    }

    private void handleGuess() {
        String guessText = guessField.getText().trim();
        int guess;

        // Cheat code: 1337
        if (guessText.equals("1337")) {
            messageLabel.setText("⚡ HACKER MODE ACTIVATED! ⚡");
            targetNumber = 1337;
            guess = 1337;
        } else {
            try {
                guess = Integer.parseInt(guessText);
            } catch (NumberFormatException e) {
                messageLabel.setText("Enter a valid number!");
                return;
            }
        }

        // Random event (5% chance)
        if (new Random().nextInt(20) == 0) {
            timeLeft += 5;
            messageLabel.setText("✨ LUCKY! +5 seconds bonus!");
        }

        if (guessedNumbers.contains(guess)) {
            messageLabel.setText("❗️ Already guessed! Penalty: -1 attempt & -5s");
            attemptsLeft--;
            timeLeft = Math.max(0, timeLeft - 5);
        } else {
            guessedNumbers.add(guess);

            if (guess == targetNumber) {
                timer.stop();
                messageLabel.setText("🎉 Correct! It was " + targetNumber + ".");
                updateStreak(true);
                showEndDialog(true);
                saveHighScore();
                disableGame();
                return;
            } else {
                if (guess < targetNumber) {
                    messageLabel.setText("Too low!");
                } else {
                    messageLabel.setText("Too high!");
                }

                timeLeft = Math.max(0, timeLeft - 5);

                if (cluesLeft > 0) {
                    String clue = getRandomClue();
                    messageLabel.setText(messageLabel.getText() + " " + clue);
                    cluesLeft--;
                }
            }

            attemptsLeft--;
        }

        if (attemptsLeft == 0 || timeLeft <= 0) {
            timer.stop();
            messageLabel.setText("Out of attempts! Number was " + targetNumber + ".");
            updateStreak(false);
            showEndDialog(false);
            disableGame();
        }

        attemptsLabel.setText("Attempts left: " + attemptsLeft);
        cluesLabel.setText("Clues left: " + cluesLeft);
        timerLabel.setText("Time left: " + timeLeft + " s");
        guessField.setText("");
    }

    private String getRandomClue() {
        Random rand = new Random();
        int clueType = rand.nextInt(7);

        return switch (clueType) {
            case 0 -> (targetNumber % 2 == 0) ? "Hint: It's even." : "Hint: It's odd.";
            case 1 -> "Hint: Between " + Math.max(1, targetNumber - 50) + " and " + Math.min(maxRange, targetNumber + 50) + ".";
            case 2 -> "Hint: Sum of digits is " + getDigitSum(targetNumber) + ".";
            case 3 -> isPrime(targetNumber) ? "Hint: It's prime." : "Hint: Not prime.";
            case 4 -> {
                int divisor = rand.nextInt(9) + 2;
                int remainder = targetNumber % divisor;
                yield "Hint: Leaves remainder " + remainder + " when divided by " + divisor + ".";
            }
            case 5 -> "Hint: Tens digit is " + (targetNumber / 10 % 10) + ".";
            case 6 -> "Hint: Units digit is " + (targetNumber % 10) + ".";
            default -> "";
        };
    }

    private int getDigitSum(int number) {
        int sum = 0;
        while (number != 0) {
            sum += number % 10;
            number /= 10;
        }
        return sum;
    }

    private boolean isPrime(int number) {
        if (number <= 1) return false;
        for (int i = 2; i <= Math.sqrt(number); i++) {
            if (number % i == 0) return false;
        }
        return true;
    }

    private void disableGame() {
        guessButton.setEnabled(false);
        guessField.setEnabled(false);
        restartButton.setEnabled(true);
        peekButton.setEnabled(false);
        timeFreezeButton.setEnabled(false);
        fiftyFiftyButton.setEnabled(false);
    }

    private void showEndDialog(boolean won) {
        String message = won ? "🎉 Well done! Next level!" : "💔 Game over.";
        JOptionPane.showMessageDialog(this, message);
    }

    // Constructor (defined after all helper methods)
    public NumberGuessingGameAdvanced() {
        loadHighScore();
        setTitle("🎯 Number Guessing Game — Advanced+");
        setSize(800, 700);
        setLocationRelativeTo(null);
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);

        JPanel panel = new JPanel() {
            @Override
            protected void paintComponent(Graphics g) {
                super.paintComponent(g);
                if (darkMode) {
                    g.setColor(Color.DARK_GRAY);
                    g.fillRect(0, 0, getWidth(), getHeight());
                } else {
                    Graphics2D g2d = (Graphics2D) g;
                    GradientPaint gradient = new GradientPaint(0, 0, Color.decode("#A7C1A8"), getWidth(), getHeight(), Color.decode("#5D8A66"));
                    g2d.setPaint(gradient);
                    g2d.fillRect(0, 0, getWidth(), getHeight());
                }
            }
        };
        panel.setLayout(new GridLayout(12, 1, 10, 10));
        panel.setBorder(BorderFactory.createEmptyBorder(20, 20, 20, 20));

        // Key listener for dark mode toggle
        addKeyListener(new KeyAdapter() {
            @Override
            public void keyPressed(KeyEvent e) {
                if (e.isControlDown() && e.getKeyCode() == KeyEvent.VK_D) {
                    toggleDarkMode();
                }
            }
        });
        setFocusable(true);

        Font titleFont = new Font("Arial", Font.BOLD, 24);
        Font inputFont = new Font("Arial", Font.BOLD, 28);
        Font buttonFont = new Font("Arial", Font.BOLD, 18);
        Color textColor = darkMode ? Color.WHITE : new Color(20, 30, 30);

        // High Score
        highScoreLabel = new JLabel("High Score: " + highScore);
        highScoreLabel.setHorizontalAlignment(SwingConstants.CENTER);
        highScoreLabel.setFont(titleFont);
        highScoreLabel.setForeground(textColor);
        panel.add(highScoreLabel);

        // Level
        levelLabel = new JLabel("Level: 1");
        levelLabel.setHorizontalAlignment(SwingConstants.CENTER);
        levelLabel.setFont(titleFont);
        levelLabel.setForeground(textColor);
        panel.add(levelLabel);

        // Streak
        streakLabel = new JLabel("Streak: 0");
        streakLabel.setHorizontalAlignment(SwingConstants.CENTER);
        streakLabel.setFont(titleFont);
        streakLabel.setForeground(textColor);
        panel.add(streakLabel);

        // Title
        JLabel titleLabel = new JLabel("Guess the Number");
        titleLabel.setHorizontalAlignment(SwingConstants.CENTER);
        titleLabel.setFont(new Font("Arial", Font.BOLD, 32));
        titleLabel.setForeground(textColor);
        panel.add(titleLabel);

        // Input Field
        guessField = new JTextField(10);
        guessField.setFont(inputFont);
        guessField.setHorizontalAlignment(SwingConstants.CENTER);
        panel.add(guessField);

        // Power-Up Buttons
        JPanel powerUpPanel = new JPanel(new GridLayout(1, 3, 10, 10));
        peekButton = new JButton("👁️ Peek (-2 clues)");
        timeFreezeButton = new JButton("⏸️ Time Freeze (-1 clue)");
        fiftyFiftyButton = new JButton("🎯 50/50 (-3 clues)");
        stylePowerUpButton(peekButton, Color.decode("#FF9F1C"));
        stylePowerUpButton(timeFreezeButton, Color.decode("#2EC4B6"));
        stylePowerUpButton(fiftyFiftyButton, Color.decode("#E71D36"));
        powerUpPanel.add(peekButton);
        powerUpPanel.add(timeFreezeButton);
        powerUpPanel.add(fiftyFiftyButton);
        panel.add(powerUpPanel);

        // Guess Button
        guessButton = new JButton("🔍 Guess");
        guessButton.setFont(buttonFont);
        guessButton.setBackground(new Color(46, 139, 87));
        guessButton.setForeground(Color.WHITE);
        addHoverEffect(guessButton, new Color(60, 179, 113));
        panel.add(guessButton);

        // Message Label
        messageLabel = new JLabel("Ready to start!");
        messageLabel.setHorizontalAlignment(SwingConstants.CENTER);
        messageLabel.setFont(titleFont);
        messageLabel.setForeground(textColor);
        panel.add(messageLabel);

        // Attempts Label
        attemptsLabel = new JLabel("Attempts left: 7");
        attemptsLabel.setHorizontalAlignment(SwingConstants.CENTER);
        attemptsLabel.setFont(titleFont);
        attemptsLabel.setForeground(darkMode ? Color.LIGHT_GRAY : new Color(70, 90, 90));
        panel.add(attemptsLabel);

        // Clues Label
        cluesLabel = new JLabel("Clues left: 5");
        cluesLabel.setHorizontalAlignment(SwingConstants.CENTER);
        cluesLabel.setFont(titleFont);
        cluesLabel.setForeground(darkMode ? Color.LIGHT_GRAY : new Color(70, 90, 90));
        panel.add(cluesLabel);

        // Timer Label
        timerLabel = new JLabel("Time left: 50 s");
        timerLabel.setHorizontalAlignment(SwingConstants.CENTER);
        timerLabel.setFont(titleFont);
        timerLabel.setForeground(Color.RED);
        panel.add(timerLabel);

        // Restart Button
        restartButton = new JButton("🔄 Restart");
        restartButton.setFont(buttonFont);
        restartButton.setBackground(Color.decode("#819A91"));
        restartButton.setForeground(Color.WHITE);
        restartButton.setEnabled(false);
        addHoverEffect(restartButton, new Color(130, 160, 150));
        panel.add(restartButton);

        add(panel);

        // Event Listeners
        guessButton.addActionListener(e -> handleGuess());
        restartButton.addActionListener(e -> startNewGame());
        peekButton.addActionListener(e -> usePeek());
        timeFreezeButton.addActionListener(e -> useTimeFreeze());
        fiftyFiftyButton.addActionListener(e -> useFiftyFifty());

        startNewGame();
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> {
            NumberGuessingGameAdvanced game = new NumberGuessingGameAdvanced();
            game.setVisible(true);
        });
    }
}