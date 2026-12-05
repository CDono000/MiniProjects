import java.awt.Component;
import java.awt.GridLayout;
import java.awt.event.MouseAdapter;
import java.awt.event.MouseEvent;
import java.util.Random;

import javax.swing.JButton;
import javax.swing.JFrame;
import javax.swing.JOptionPane;
import javax.swing.SwingUtilities;
 
public class MineSweeper {
    public static void main(String[] args) {
        if (args == null){
            System.out.println("Select a difficulty: \n    Begginer - 9x9, 10 mines\n    Intermediate - 16x16, 40 mines\n    Expert - 30x16, 99 mines");
        }

        //Creates Randomiser
        Random rng = new Random();

        //Gets the difficulty
        String difficulty = args[0].toLowerCase();

        //Initilises the dimensions of the board and the number of mines
        int width, height, mines;
        switch (difficulty){
            case "b" -> {
                width = 9; height = 9; mines = 10;
            }
            case "i" -> {
                width = 16; height = 16; mines = 40;
            }
            case "e" -> {
                width = 30; height = 16; mines = 99;
            }
            default -> {
                width = 0; height = 0; mines = 0;
            }
        }

        // Places all the mines
        int[][] board = new int[height][width];
        for (int i = 0; i < mines; i++){
            int XCoord = rng.nextInt(width);
            int YCoord = rng.nextInt(height);
            while (board[YCoord][XCoord] == -1){
                XCoord = rng.nextInt(width);
                YCoord = rng.nextInt(height);
            }
            board[YCoord][XCoord] = -1;

        }

        for (int y = 0; y < height; y++){
            for (int x = 0; x < width; x++){
                if (board[y][x] != -1){
                    int count = 0;
                    for (int yInc = -1; yInc < 2; yInc++){
                        if (0<= y+yInc && y+yInc < height){
                            for (int xInc = -1; xInc < 2; xInc++){
                                if (0 <= x+xInc && x+xInc < width && (yInc != 0 || xInc !=0) && board[y+yInc][x+xInc] == -1){count++;}
                            }
                        }
                    }
                    board[y][x] = count;
                }
            }
        }
        

        //Creating the window
        JFrame game = new JFrame("Game");
        game.setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        game.setSize(900, 900); // Width x Height
        game.setLayout(new GridLayout(height, width));

        for (int y = 0; y < height; y++){
            for (int x = 0; x < width; x++){
                JButton button = new JButton();
                button.putClientProperty("val", board[y][x]);
                button.addMouseListener(new MouseAdapter() {
                    public void mousePressed(MouseEvent e){
                        if (SwingUtilities.isLeftMouseButton(e)){
                            JButton button = (JButton) e.getSource();
                            int val = (int) button.getClientProperty("val");
                            button.setText(Integer.toString(val));
                            if (val== -1){
                                JOptionPane.showMessageDialog(new JFrame(),"GAME OVER");
                                game.dispose();
                                System.exit(0);
                            }
                            else{
                                int count = 0;
                                Component[] vals = game.getContentPane().getComponents();
                                for (int i=0;i < vals.length;i++){
                                    JButton b = (JButton) vals[i];
                                    String text = b.getText();
                                    String value = Integer.toString((int) b.getClientProperty("val"));
                                    if (!text.equals(value)){count++;}
                                }
                                if (count == mines){
                                    JOptionPane.showMessageDialog(new JFrame(),"YOU WIN");
                                    game.dispose();
                                    System.exit(0);
                                }
                            }
                        }
                        else if (SwingUtilities.isRightMouseButton(e)){
                            button.setText("FLAG");
                        }
                    }
                });
                game.add(button);
            }
        }

        game.setVisible(true);
    }
}