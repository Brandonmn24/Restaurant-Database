import tkinter as tk
from tkinter import ttk, messagebox
import psycopg2
from psycopg2 import Error
from datetime import datetime
import re

class RestaurantUI:
    def __init__(self, root):
        self.root = root
        self.root.title("Restaurant Management System")
        self.root.geometry("800x600")
        
        # Database connection
        self.conn = None
        self.cursor = None
        self.connect_to_db()
        
        # Available tables (will be populated after connection)
        self.available_tables = []
        
        # Create notebook for tabs
        self.notebook = ttk.Notebook(root)
        self.notebook.pack(expand=True, fill='both', padx=10, pady=5)
        
        # Create tabs
        self.crud_tab = ttk.Frame(self.notebook)
        self.query_tab = ttk.Frame(self.notebook)
        self.view_tab = ttk.Frame(self.notebook)
        
        self.notebook.add(self.crud_tab, text='CRUD Operations')
        self.notebook.add(self.query_tab, text='Table View')
        self.notebook.add(self.view_tab, text='Supervisor Hours')
        
        # If connection successful, get available tables
        if self.conn and self.cursor:
            self.load_available_tables()
        
        # Initialize tabs
        self.setup_crud_tab()
        self.setup_query_tab()
        self.setup_view_tab()

    def connect_to_db(self):
        """Establish database connection"""
        try:
            # Create connection dialog
            dialog = tk.Toplevel(self.root)
            dialog.title("Database Connection")
            dialog.geometry("300x200")
            dialog.transient(self.root)
            
            # Connection fields
            ttk.Label(dialog, text="Host:").pack(pady=5)
            host_entry = ttk.Entry(dialog)
            host_entry.pack()
            host_entry.insert(0, "localhost")
            
            ttk.Label(dialog, text="Database:").pack(pady=5)
            db_entry = ttk.Entry(dialog)
            db_entry.pack()
            
            ttk.Label(dialog, text="User:").pack(pady=5)
            user_entry = ttk.Entry(dialog)
            user_entry.pack()
            
            ttk.Label(dialog, text="Password:").pack(pady=5)
            pass_entry = ttk.Entry(dialog, show="*")
            pass_entry.pack()
            
            def try_connect():
                try:
                    self.conn = psycopg2.connect(
                        host=host_entry.get(),
                        database=db_entry.get(),
                        user=user_entry.get(),
                        password=pass_entry.get()
                    )
                    self.cursor = self.conn.cursor()
                    dialog.destroy()
                    messagebox.showinfo("Success", "Connected to database successfully!")
                    
                    # Load available tables after successful connection
                    self.load_available_tables()
                except Error as e:
                    messagebox.showerror("Error", f"Failed to connect to database:\n{str(e)}")
            
            ttk.Button(dialog, text="Connect", command=try_connect).pack(pady=10)
            
            # Make dialog modal
            dialog.grab_set()
            self.root.wait_window(dialog)
            
            if not self.conn:
                raise Exception("No database connection established")
                
        except Error as e:
            messagebox.showerror("Error", f"Database connection failed:\n{str(e)}")
            self.root.destroy()
    
    def load_available_tables(self):
        """Load all available tables from the database"""
        try:
            # Query to get all user-defined tables in the public schema
            self.cursor.execute("""
                SELECT table_name
                FROM information_schema.tables
                WHERE table_schema = 'public'
                AND table_type = 'BASE TABLE'
            """)
            
            # Get the table names and sort them
            self.available_tables = [row[0] for row in self.cursor.fetchall()]
            self.available_tables.sort()
            
        except Error as e:
            messagebox.showerror("Error", f"Failed to load tables: {str(e)}")
            self.available_tables = ['Customer', 'Employee', 'Reservation']  # Fallback to default tables

    def setup_crud_tab(self):
        """Setup the CRUD operations tab"""
        # Table selection
        table_frame = ttk.LabelFrame(self.crud_tab, text="Table Selection")
        table_frame.pack(fill='x', padx=5, pady=5)
        
        self.table_var = tk.StringVar()
        
        # Use available_tables if it has been populated, otherwise use default tables
        tables = self.available_tables if self.available_tables else ['Customer', 'Employee', 'Reservation']
        
        if tables:
            self.table_var.set(tables[0])
        
        # Use dropdown instead of radio buttons for scalability with more tables
        table_combobox = ttk.Combobox(table_frame, textvariable=self.table_var, values=tables)
        table_combobox.pack(side='left', padx=10, pady=5)
        table_combobox.bind("<<ComboboxSelected>>", lambda e: self.update_crud_fields())
        
        # Operation selection
        op_frame = ttk.LabelFrame(self.crud_tab, text="Operation")
        op_frame.pack(fill='x', padx=5, pady=5)
        
        self.operation_var = tk.StringVar()
        operations = ['Insert', 'Update', 'Delete']
        self.operation_var.set(operations[0])
        
        for op in operations:
            ttk.Radiobutton(op_frame, text=op, variable=self.operation_var, 
                          value=op, command=self.update_crud_fields).pack(side='left', padx=10)
        
        # Fields frame
        self.fields_frame = ttk.LabelFrame(self.crud_tab, text="Fields")
        self.fields_frame.pack(fill='both', expand=True, padx=5, pady=5)
        
        # Initialize fields
        self.field_entries = {}
        self.update_crud_fields()
        
        # Submit button
        ttk.Button(self.crud_tab, text="Submit", command=self.execute_crud).pack(pady=10)

    def update_crud_fields(self):
        """Update fields based on selected table and operation"""
        # Clear existing fields
        for widget in self.fields_frame.winfo_children():
            widget.destroy()
        self.field_entries.clear()
        
        table = self.table_var.get()
        operation = self.operation_var.get()
        
        try:
            # Get table fields dynamically from the database
            self.cursor.execute(f"""
                SELECT column_name, data_type 
                FROM information_schema.columns 
                WHERE table_name = '{table}' 
                ORDER BY ordinal_position
            """)
            
            columns = self.cursor.fetchall()
            if not columns:
                messagebox.showwarning("Warning", f"No columns found for table {table}")
                return
                
            # Assume first column is the primary key
            pk_field = columns[0][0]
            
            # Filter fields based on operation
            if operation == 'Delete':
                # Only show PK for delete operations
                columns = [columns[0]]
            
            # Create fields
            for i, (field, data_type) in enumerate(columns):
                frame = ttk.Frame(self.fields_frame)
                frame.pack(fill='x', padx=5, pady=2)
                
                type_hint = f" ({data_type})"
                ttk.Label(frame, text=f"{field}{type_hint}:").pack(side='left')
                entry = ttk.Entry(frame, width=40)
                entry.pack(side='left', padx=5, fill='x', expand=True)
                
                if operation == 'Update' and i == 0:  # PK field in update operation
                    entry.config(state='normal')
                
                self.field_entries[field] = entry
                
        except Error as e:
            messagebox.showerror("Error", f"Failed to get table fields: {str(e)}")

    def validate_input(self, table, data):
        """Validate input data"""
        errors = []
        
        try:
            # Get column information for the table
            self.cursor.execute(f"""
                SELECT column_name, data_type, is_nullable 
                FROM information_schema.columns 
                WHERE table_name = '{table}'
            """)
            
            columns = {row[0]: {'type': row[1], 'nullable': row[2] == 'YES'} for row in self.cursor.fetchall()}
            
            # Check for empty required fields
            for field, value in data.items():
                if field in columns and not columns[field]['nullable'] and not value.strip():
                    errors.append(f"{field} cannot be empty")
            
                # Type validation based on data_type
                if value.strip():
                    data_type = columns.get(field, {}).get('type', '').lower()
                    
                    # Validate numbers
                    if any(num_type in data_type for num_type in ['int', 'serial', 'numeric', 'decimal', 'float']):
                        try:
                            if 'decimal' in data_type or 'numeric' in data_type or 'float' in data_type:
                                float(value)
                            else:
                                int(value)
                        except ValueError:
                            errors.append(f"{field} must be a valid number")
                    
                    # Validate dates
                    elif 'date' in data_type:
                        try:
                            datetime.strptime(value, '%Y-%m-%d')
                        except ValueError:
                            errors.append(f"{field} must be in YYYY-MM-DD format")
                    
                    # Validate timestamps
                    elif 'timestamp' in data_type or 'time' in data_type:
                        if 'timestamp' in data_type:
                            try:
                                datetime.strptime(value, '%Y-%m-%d %H:%M:%S')
                            except ValueError:
                                errors.append(f"{field} must be in YYYY-MM-DD HH:MM:SS format")
                        elif 'time' in data_type:
                            try:
                                # Try to parse as time
                                datetime.strptime(value, '%H:%M:%S')
                            except ValueError:
                                errors.append(f"{field} must be in HH:MM:SS format")
        
        except Error as e:
            errors.append(f"Validation error: {str(e)}")
        
        if errors:
            raise ValueError("\n".join(errors))

    def execute_crud(self):
        """Execute the selected CRUD operation"""
        try:
            table = self.table_var.get()
            operation = self.operation_var.get()
            
            # Gather data from fields
            data = {field: entry.get().strip() 
                   for field, entry in self.field_entries.items()}
            
            # Validate input
            self.validate_input(table, data)
            
            # Get the primary key field
            self.cursor.execute(f"""
                SELECT a.attname
                FROM   pg_index i
                JOIN   pg_attribute a ON a.attrelid = i.indrelid
                                    AND a.attnum = ANY(i.indkey)
                WHERE  i.indrelid = '{table}'::regclass
                AND    i.indisprimary;
            """)
            
            result = self.cursor.fetchone()
            pk_field = result[0] if result else list(data.keys())[0]  # Fallback to first field if no PK found
            
            # Prepare and execute query
            if operation == 'Insert':
                fields = ', '.join(data.keys())
                placeholders = ', '.join(['%s'] * len(data))
                query = f"INSERT INTO {table} ({fields}) VALUES ({placeholders})"
                self.cursor.execute(query, list(data.values()))
                
            elif operation == 'Update':
                pk_value = data[pk_field]
                update_fields = [f"{field} = %s" for field in data.keys() if field != pk_field]
                if update_fields:  # Make sure there are fields to update
                    query = f"UPDATE {table} SET {', '.join(update_fields)} WHERE {pk_field} = %s"
                    values = [data[field] for field in data.keys() if field != pk_field] + [pk_value]
                    self.cursor.execute(query, values)
                else:
                    messagebox.showwarning("Warning", "No fields to update")
                
            else:  # Delete
                query = f"DELETE FROM {table} WHERE {pk_field} = %s"
                self.cursor.execute(query, [data[pk_field]])
            
            self.conn.commit()
            messagebox.showinfo("Success", f"{operation} operation completed successfully!")
            
            # Clear fields after successful operation
            for entry in self.field_entries.values():
                entry.delete(0, tk.END)
                
        except (Error, ValueError) as e:
            self.conn.rollback()
            messagebox.showerror("Error", str(e))

    def setup_query_tab(self):
        """Setup the query tab"""
        # Table selection
        frame = ttk.Frame(self.query_tab)
        frame.pack(fill='x', padx=5, pady=5)
        
        ttk.Label(frame, text="Select Table:").pack(side='left')
        self.query_table_var = tk.StringVar()
        
        # Use available_tables if it has been populated, otherwise use default tables
        tables = self.available_tables if self.available_tables else ['Customer', 'Employee', 'Reservation']
        
        if tables:
            self.query_table_var.set(tables[0])
        
        self.query_table_combobox = ttk.Combobox(frame, textvariable=self.query_table_var, values=tables)
        self.query_table_combobox.pack(side='left', padx=5)
        
        ttk.Button(frame, text="View Table", command=self.execute_query).pack(side='left', padx=5)
        
        # Treeview for results
        self.query_tree = ttk.Treeview(self.query_tab)
        self.query_tree.pack(fill='both', expand=True, padx=5, pady=5)
        
        # Scrollbars
        x_scroll = ttk.Scrollbar(self.query_tab, orient='horizontal', 
                               command=self.query_tree.xview)
        x_scroll.pack(fill='x', side='bottom')
        
        y_scroll = ttk.Scrollbar(self.query_tab, orient='vertical', 
                               command=self.query_tree.yview)
        y_scroll.pack(fill='y', side='right')
        
        self.query_tree.configure(xscrollcommand=x_scroll.set, 
                                yscrollcommand=y_scroll.set)

    def execute_query(self):
        """Execute query and display results"""
        try:
            table = self.query_table_var.get()
            
            # Get column names
            self.cursor.execute(f"SELECT * FROM {table} LIMIT 0")
            columns = [desc[0] for desc in self.cursor.description]
            
            # Configure treeview
            self.query_tree.delete(*self.query_tree.get_children())
            self.query_tree['columns'] = columns
            self.query_tree['show'] = 'headings'
            
            for col in columns:
                self.query_tree.heading(col, text=col)
                self.query_tree.column(col, width=100)
            
            # Execute query and populate treeview
            self.cursor.execute(f"SELECT * FROM {table}")
            for row in self.cursor.fetchall():
                self.query_tree.insert('', 'end', values=row)
                
        except Error as e:
            messagebox.showerror("Error", str(e))

    def setup_view_tab(self):
        """Setup the view tab"""
        # Treeview for results
        self.view_tree = ttk.Treeview(self.view_tab)
        self.view_tree.pack(fill='both', expand=True, padx=5, pady=5)
        
        # Scrollbars
        x_scroll = ttk.Scrollbar(self.view_tab, orient='horizontal', 
                               command=self.view_tree.xview)
        x_scroll.pack(fill='x', side='bottom')
        
        y_scroll = ttk.Scrollbar(self.view_tab, orient='vertical', 
                               command=self.view_tree.yview)
        y_scroll.pack(fill='y', side='right')
        
        self.view_tree.configure(xscrollcommand=x_scroll.set, 
                               yscrollcommand=y_scroll.set)
        
        # Refresh button
        ttk.Button(self.view_tab, text="Refresh View", 
                  command=self.refresh_view).pack(pady=5)
        
        # Initial load
        self.refresh_view()

    def refresh_view(self):
        """Refresh the supervisor hours view"""
        try:
            # Get column names
            self.cursor.execute("SELECT * FROM supervisor_total_hours_view LIMIT 0")
            columns = [desc[0] for desc in self.cursor.description]
            
            # Configure treeview
            self.view_tree.delete(*self.view_tree.get_children())
            self.view_tree['columns'] = columns
            self.view_tree['show'] = 'headings'
            
            for col in columns:
                self.view_tree.heading(col, text=col)
                self.view_tree.column(col, width=100)
            
            # Execute query and populate treeview
            self.cursor.execute("SELECT * FROM supervisor_total_hours_view")
            for row in self.cursor.fetchall():
                self.view_tree.insert('', 'end', values=row)
                
        except Error as e:
            messagebox.showerror("Error", str(e))

    def __del__(self):
        """Cleanup database connection"""
        if self.cursor:
            self.cursor.close()
        if self.conn:
            self.conn.close()

if __name__ == "__main__":
    root = tk.Tk()
    app = RestaurantUI(root)
    root.mainloop() 