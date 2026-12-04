package ejss.localization;

import java.awt.Component;
import java.awt.Container;
import java.awt.Window;
import java.util.Locale;
import java.util.ResourceBundle;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import javax.swing.AbstractButton;
import javax.swing.JComponent;
import javax.swing.JDialog;
import javax.swing.SwingUtilities;
import javax.swing.JLabel;
import javax.swing.JMenu;
import javax.swing.JTabbedPane;
import javax.swing.JTable;
import javax.swing.JTree;
import javax.swing.Timer;
import javax.swing.border.TitledBorder;
import javax.swing.table.TableColumn;
import javax.swing.tree.DefaultMutableTreeNode;
import javax.swing.tree.TreeCellRenderer;
import org.ejs.tool.Osejs;
import org.ejs.tool.edition.html_view.ElementEditor;

public final class ChineseEditor {
    private static final Locale CHINESE = Locale.SIMPLIFIED_CHINESE;
    private static final String TREE_RENDERER =
        "org.ejs.tool.edition.html_view.ElementsTree$MyRenderer";
    private static final ResourceBundle DISPLAY =
        ResourceBundle.getBundle("ejss.localization.Display", CHINESE);
    private static final String PROPERTY_LISTENER =
        "org.ejs.tool.edition.html_view.ElementEditor$PropertyLabelMouseListener";
    private static final Pattern COMPONENT_NAME = Pattern.compile("^([A-Za-z][A-Za-z0-9]*)\\s*:\\s*(.+)$");
    private static final Pattern ORDINAL = Pattern.compile("^(.+?)(\\d+)$");

    private ChineseEditor() {}

    public static void main(String[] args) {
        Osejs.main(args);
        Timer timer = new Timer(450, event -> refresh());
        timer.start();
    }

    static void refresh() {
        for (Window window : Window.getWindows()) {
            if (window.isShowing()) translateComponent(window);
        }
    }

    private static void translateComponent(Component component) {
        if (component instanceof JComponent swing) {
            String tooltip = swing.getToolTipText();
            String translatedTooltip = tooltip(tooltip);
            if (changed(tooltip, translatedTooltip)) swing.setToolTipText(translatedTooltip);
            if (swing.getBorder() instanceof TitledBorder border) {
                String title = border.getTitle();
                String translated = label(title);
                if (changed(title, translated)) {
                    border.setTitle(translated);
                    swing.repaint();
                }
            }
        }
        if (component instanceof JTree tree
                && tree.getCellRenderer() != null
                && TREE_RENDERER.equals(tree.getCellRenderer().getClass().getName())) {
            tree.setCellRenderer(new ChineseTreeRenderer(tree.getCellRenderer()));
            javax.swing.ToolTipManager.sharedInstance().registerComponent(tree);
        } else if (component instanceof JLabel item) {
            if (!translateProperty(item)) {
                String text = item.getText();
                String translated = label(text);
                if (changed(text, translated)) item.setText(translated);
            }
        } else if (component instanceof AbstractButton button) {
            String text = button.getText();
            String translated = label(text);
            if (changed(text, translated)) {
                String command = button.getActionCommand();
                button.setText(translated);
                if (command != null) button.setActionCommand(command);
            }
        } else if (component instanceof JTabbedPane tabs) {
            for (int index = 0; index < tabs.getTabCount(); index++) {
                String text = tabs.getTitleAt(index);
                String translated = label(text);
                if (changed(text, translated)) tabs.setTitleAt(index, translated);
            }
        } else if (component instanceof JTable table) {
            for (int index = 0; index < table.getColumnModel().getColumnCount(); index++) {
                TableColumn column = table.getColumnModel().getColumn(index);
                if (column.getHeaderValue() instanceof String text) {
                    String translated = label(text);
                    if (changed(text, translated)) {
                        column.setHeaderValue(translated);
                        if (table.getTableHeader() != null) table.getTableHeader().repaint();
                    }
                }
            }
        }
        if (component instanceof JMenu menu) {
            for (Component child : menu.getMenuComponents()) translateComponent(child);
        } else if (component instanceof Container container) {
            for (Component child : container.getComponents()) translateComponent(child);
        }
    }

    private static boolean translateProperty(JLabel item) {
        if (Boolean.TRUE.equals(item.getClientProperty("ejss.zhCN.property"))) return true;
        boolean isProperty = false;
        for (var listener : item.getMouseListeners()) {
            if (PROPERTY_LISTENER.equals(listener.getClass().getName())) {
                isProperty = true;
                break;
            }
        }
        if (!isProperty) return false;
        String original = item.getText();
        if (original == null || original.isBlank()) return false;
        String key = "property." + original;
        String translated = DISPLAY.containsKey(key) ? DISPLAY.getString(key) : "组件属性";
        item.setText(translated);
        item.setToolTipText(translated + "（属性标识符：" + original + "）");
        item.putClientProperty("ejss.zhCN.property", Boolean.TRUE);
        if (SwingUtilities.getWindowAncestor(item) instanceof JDialog dialog
                && !dialog.getTitle().startsWith("组件属性")) {
            Matcher token = Pattern.compile("[A-Za-z][A-Za-z0-9]*").matcher(dialog.getTitle());
            String name = token.find() ? alias(token.group()) : null;
            dialog.setTitle(name == null ? "组件属性" : "组件属性 · " + name);
        }
        return true;
    }

    private static boolean changed(String source, String target) {
        return source != null && !source.equals(target);
    }

    private static String label(String text) {
        if (text == null || text.isBlank()) return text;
        return DISPLAY.containsKey("label." + text) ? DISPLAY.getString("label." + text) : text;
    }

    private static String tooltip(String text) {
        if (text == null) return null;
        Matcher match = COMPONENT_NAME.matcher(text);
        if (match.matches()) {
            String name = componentType(match.group(1));
            if (name != null) return name + "：" + label(match.group(2));
        }
        return label(text);
    }

    private static String componentType(String qualified) {
        if (qualified == null || qualified.isEmpty()) return null;
        int split = qualified.lastIndexOf('.');
        String name = qualified.substring(split + 1);
        String key = "component." + name.toLowerCase(Locale.ROOT);
        return DISPLAY.containsKey(key) ? DISPLAY.getString(key) : null;
    }

    private static String alias(String name) {
        String key = "node." + name.toLowerCase(Locale.ROOT);
        if (DISPLAY.containsKey(key)) return DISPLAY.getString(key);
        Matcher number = ORDINAL.matcher(name);
        if (number.matches()) {
            String base = alias(number.group(1));
            if (base != null) return base + " " + number.group(2);
        }
        return componentType(name);
    }

    private static final class ChineseTreeRenderer implements TreeCellRenderer {
        private final TreeCellRenderer original;

        ChineseTreeRenderer(TreeCellRenderer original) {
            this.original = original;
        }

        @Override
        public Component getTreeCellRendererComponent(JTree tree, Object value, boolean selected,
                boolean expanded, boolean leaf, int row, boolean hasFocus) {
            Component result = original.getTreeCellRendererComponent(tree, value, selected, expanded, leaf, row, hasFocus);
            if (result instanceof JLabel label && value instanceof DefaultMutableTreeNode node) {
                label.setToolTipText(null);
                if (node.isRoot()) {
                    label.setText("仿真视图");
                } else if (node.getUserObject() instanceof ElementEditor editor) {
                    String id = editor.getName();
                    if (id != null) {
                        label.setToolTipText("模型标识符：" + id);
                        if (id.matches(".*\\p{IsHan}.*")) {
                            label.setText(id);
                        } else {
                            String name = alias(id);
                            if (name == null) {
                                String type = componentType(editor.getClassname());
                                name = (type == null ? "组件" : type) + " · 第 " + (row + 1) + " 行";
                            }
                            label.setText(name);
                        }
                    }
                }
            }
            return result;
        }
    }
}