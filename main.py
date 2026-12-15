import tkinter as tk
from tkinter import ttk, messagebox
from database import get_connection
from datetime import date, datetime
from decimal import Decimal, InvalidOperation

class ReliefLinkApp(tk.Tk):

    def __init__(self):
        super().__init__()

        # Main window settings
        self.title("ReliefLink - Disaster Relief Management")
        self.geometry("1100x700")
        self.minsize(900, 600)
        self.configure(bg="#F4F6FA")

        # Header
        header = tk.Frame(self, bg="#173B57", height=75)
        header.pack(fill="x")
        header.pack_propagate(False)

        tk.Label(
            header,
            text="ReliefLink",
            font=("Segoe UI", 22, "bold"),
            fg="white",
            bg="#173B57"
        ).pack(side="left", padx=25)

        tk.Label(
            header,
            text="Disaster Relief Management System",
            font=("Segoe UI", 11),
            fg="#DCE6EF",
            bg="#173B57"
        ).pack(side="left", padx=10)

        # Main area
        main_area = tk.Frame(self, bg="#F4F6FA")
        main_area.pack(fill="both", expand=True)

        # Sidebar
        sidebar = tk.Frame(main_area, bg="#FFFFFF", width=220)
        sidebar.pack(side="left", fill="y")
        sidebar.pack_propagate(False)

        tk.Label(
            sidebar,
            text="MAIN MENU",
            font=("Segoe UI", 10, "bold"),
            fg="#7A8793",
            bg="white"
        ).pack(anchor="w", padx=20, pady=(25, 15))

        # Content area
        self.content = tk.Frame(main_area, bg="#F4F6FA")
        self.content.pack(side="left", fill="both", expand=True)

        # Navigation buttons
        pages = [
            "Dashboard",
            "Donors",
            "Pledges",
            "Needs Assessments",
            "Delivery Slots",
            "Reports"
        ]

        for page in pages:
            tk.Button(
                sidebar,
                text=page,
                font=("Segoe UI", 11),
                anchor="w",
                bg="white",
                fg="#263746",
                activebackground="#E8F0F6",
                relief="flat",
                bd=0,
                padx=20,
                pady=13,
                command=lambda p=page: self.show_page(p)
            ).pack(fill="x")

        # Initial page
        self.show_page("Dashboard")

        # Bottom status bar
        tk.Label(
            self,
            text="Database: Not connected yet",
            font=("Segoe UI", 9),
            fg="#7A8793",
            bg="#E8EDF2",
            anchor="w",
            padx=15,
            pady=7
        ).pack(side="bottom", fill="x")

    
    def show_page(self, page_name):

        # Clear the current page
        for widget in self.content.winfo_children():
            widget.destroy()

        # Page heading
        tk.Label(
            self.content,
            text=page_name,
            font=("Segoe UI", 24, "bold"),
            fg="#173B57",
            bg="#F4F6FA"
        ).pack(anchor="w", padx=30, pady=(30, 5))

        tk.Label(
            self.content,
            text="ReliefLink management system",
            font=("Segoe UI", 11),
            fg="#7A8793",
            bg="#F4F6FA"
        ).pack(anchor="w", padx=30)

        # Dashboard
        if page_name == "Dashboard":

            cards = tk.Frame(self.content, bg="#F4F6FA")
            cards.pack(fill="x", padx=30, pady=30)

            card_titles = [
                "Donors",
                "Pledges",
                "Needs Assessments"
            ]

            for i, title in enumerate(card_titles):

                card = tk.Frame(
                    cards,
                    bg="white",
                    width=220,
                    height=120,
                    highlightbackground="#DCE3EA",
                    highlightthickness=1
                )
                card.grid(row=0, column=i, padx=10, sticky="nsew")
                card.grid_propagate(False)

                tk.Label(
                    card,
                    text=title,
                    font=("Segoe UI", 12, "bold"),
                    fg="#263746",
                    bg="white"
                ).pack(anchor="w", padx=18, pady=(20, 5))

                tk.Label(
                    card,
                    text="Management section",
                    font=("Segoe UI", 10),
                    fg="#7A8793",
                    bg="white"
                ).pack(anchor="w", padx=18)

            cards.grid_columnconfigure(0, weight=1)
            cards.grid_columnconfigure(1, weight=1)
            cards.grid_columnconfigure(2, weight=1)

        # Donor Registration
        
        elif page_name == "Pledges":

            # Pledge form container
            form = tk.Frame(
                self.content,
                bg="white",
                padx=30,
                pady=25,
                highlightbackground="#DCE3EA",
                highlightthickness=1
            )
            form.pack(fill="x", padx=30, pady=30)

            # Donor selection
            tk.Label(
                form,
                text="Select Donor",
                font=("Segoe UI", 11),
                bg="white"
            ).grid(row=0, column=0, sticky="w", pady=12)

            self.pledge_donor_combo = ttk.Combobox(
                form,
                state="readonly",
                font=("Segoe UI", 11),
                width=33
            )
            self.pledge_donor_combo.grid(
                row=0, column=1, sticky="ew", padx=20
            )

            # Pledge Type
            tk.Label(
                form,
                text="Pledge Type",
                font=("Segoe UI", 11),
                bg="white"
            ).grid(row=1, column=0, sticky="w", pady=12)

            self.pledge_type_combo = ttk.Combobox(
                form,
                values=["Goods", "Money"],
                state="readonly",
                font=("Segoe UI", 11),
                width=33
            )
            self.pledge_type_combo.grid(
                row=1, column=1, sticky="ew", padx=20
            )

            # Pledge Date
            tk.Label(
                form,
                text="Pledge Date (YYYY-MM-DD)",
                font=("Segoe UI", 11),
                bg="white"
            ).grid(row=2, column=0, sticky="w", pady=12)

            self.pledge_date_entry = tk.Entry(
                form,
                font=("Segoe UI", 11)
            )
            self.pledge_date_entry.grid(
                row=2, column=1, sticky="ew", padx=20
            )

            # Set today's date automatically
            self.pledge_date_entry.insert(
                0, date.today().isoformat()
            )

            # Delivery Slot
            tk.Label(
                form,
                text="Delivery Slot (YYYY-MM-DD HH:MM)",
                font=("Segoe UI", 11),
                bg="white"
            ).grid(row=3, column=0, sticky="w", pady=12)

            self.slot_date_entry = tk.Entry(
                form,
                font=("Segoe UI", 11)
            )
            self.slot_date_entry.grid(
                row=3, column=1, sticky="ew", padx=20
            )

            # Pledged Amount
            tk.Label(
                form,
                text="Pledged Amount (EGP, Money only)",
                font=("Segoe UI", 11),
                bg="white"
            ).grid(row=4, column=0, sticky="w", pady=12)

            self.pledged_amount_entry = tk.Entry(
                form,
                font=("Segoe UI", 11)
            )
            self.pledged_amount_entry.grid(
                row=4, column=1, sticky="ew", padx=20
            )

            form.grid_columnconfigure(1, weight=1)

            # Create Pledge button
            tk.Button(
                form,
                text="Create Pledge",
                font=("Segoe UI", 11, "bold"),
                bg="#173B57",
                fg="white",
                activebackground="#245879",
                activeforeground="white",
                relief="flat",
                padx=20,
                pady=10,
                command=self.create_pledge
            ).grid(
                row=5, column=1, sticky="e", pady=(25, 5)
            )

            # Load donors from SQL Server
            self.load_donors()

        
        elif page_name == "Needs Assessments":

            form = tk.Frame(
                self.content,
                bg="white",
                padx=30,
                pady=25,
                highlightbackground="#DCE3EA",
                highlightthickness=1
            )
            form.pack(fill="x", padx=30, pady=30)

            # Select pending assessment
            tk.Label(
                form,
                text="Pending Assessment",
                font=("Segoe UI", 11),
                bg="white"
            ).grid(row=0, column=0, sticky="w", pady=12)

            self.assessment_combo = ttk.Combobox(
                form,
                state="readonly",
                font=("Segoe UI", 11),
                width=40
            )
            self.assessment_combo.grid(
                row=0, column=1, sticky="ew", padx=20
            )

            # Select Coalition Planner
            tk.Label(
                form,
                text="Approved By",
                font=("Segoe UI", 11),
                bg="white"
            ).grid(row=1, column=0, sticky="w", pady=12)

            self.planner_combo = ttk.Combobox(
                form,
                state="readonly",
                font=("Segoe UI", 11),
                width=40
            )
            self.planner_combo.grid(
                row=1, column=1, sticky="ew", padx=20
            )

            form.grid_columnconfigure(1, weight=1)

            # Approval button
            tk.Button(
                form,
                text="Approve Assessment",
                font=("Segoe UI", 11, "bold"),
                bg="#173B57",
                fg="white",
                activebackground="#245879",
                activeforeground="white",
                relief="flat",
                padx=20,
                pady=10,
                command=self.approve_assessment
            ).grid(
                row=2, column=1, sticky="e", pady=(25, 5)
            )

            # Load information from database
            self.load_pending_assessments()
            self.load_planners()

        
        elif page_name == "Delivery Slots":

            form = tk.Frame(
                self.content,
                bg="white",
                padx=30,
                pady=25,
                highlightbackground="#DCE3EA",
                highlightthickness=1
            )
            form.pack(fill="x", padx=30, pady=30)

            # Select an existing Goods pledge
            tk.Label(
                form,
                text="Select Goods Pledge",
                font=("Segoe UI", 11),
                bg="white"
            ).grid(row=0, column=0, sticky="w", pady=12)

            self.goods_pledge_combo = ttk.Combobox(
                form,
                state="readonly",
                font=("Segoe UI", 11),
                width=45
            )
            self.goods_pledge_combo.grid(
                row=0, column=1, sticky="ew", padx=20
            )

            # Enter the new delivery slot
            tk.Label(
                form,
                text="New Delivery Slot (YYYY-MM-DD HH:MM)",
                font=("Segoe UI", 11),
                bg="white"
            ).grid(row=1, column=0, sticky="w", pady=12)

            self.new_slot_entry = tk.Entry(
                form,
                font=("Segoe UI", 11)
            )
            self.new_slot_entry.grid(
                row=1, column=1, sticky="ew", padx=20
            )

            form.grid_columnconfigure(1, weight=1)

            # Update button
            tk.Button(
                form,
                text="Update Delivery Slot",
                font=("Segoe UI", 11, "bold"),
                bg="#173B57",
                fg="white",
                activebackground="#245879",
                activeforeground="white",
                relief="flat",
                padx=20,
                pady=10,
                command=self.update_delivery_slot
            ).grid(
                row=2, column=1, sticky="e", pady=(25, 5)
            )

            # Load existing Goods pledges
            self.load_goods_pledges()

        # Other pages
        else:
            tk.Label(
                self.content,
                text=f"The {page_name} screen will be built here.",
                font=("Segoe UI", 12),
                fg="#526475",
                bg="#F4F6FA"
            ).pack(anchor="w", padx=30, pady=30)


    
    def check_donor_form(self):

        # Get the values entered by the user
        donor_name = self.donor_name_entry.get().strip()
        donor_type = self.donor_type_combo.get()
        contact_name = self.contact_name_entry.get().strip()
        phone = self.phone_entry.get().strip()
        email = self.email_entry.get().strip()

        # Validate required fields
        if donor_name == "" or donor_type == "":
            messagebox.showwarning(
                "Missing Information",
                "Please enter the donor name and select a donor type."
            )
            return

        connection = None
        cursor = None

        try:
            # Connect to SQL Server
            connection = get_connection()
            cursor = connection.cursor()

            # Insert donor into the database
            cursor.execute(
                """
                INSERT INTO DONOR
                (donor_name, donor_type, contact_name, phone, email)
                VALUES (?, ?, ?, ?, ?)
                """,
                (
                    donor_name,
                    donor_type,
                    contact_name if contact_name else None,
                    phone if phone else None,
                    email if email else None
                )
            )

            # Save the changes
            connection.commit()

            messagebox.showinfo(
                "Success",
                "Donor registered successfully!"
            )

            # Clear the form after successful insertion
            self.donor_name_entry.delete(0, tk.END)
            self.donor_type_combo.set("")
            self.contact_name_entry.delete(0, tk.END)
            self.phone_entry.delete(0, tk.END)
            self.email_entry.delete(0, tk.END)

        except Exception as error:

            # Undo changes if something goes wrong
            if connection is not None:
                connection.rollback()

            messagebox.showerror(
                "Database Error",
                f"Could not register donor.\n\n{error}"
            )

        finally:

            # Close database resources
            if cursor is not None:
                cursor.close()

            if connection is not None:
                connection.close()



    def load_donors(self):

        connection = None
        cursor = None

        try:
            connection = get_connection()
            cursor = connection.cursor()

            cursor.execute(
                "SELECT donor_id, donor_name FROM DONOR ORDER BY donor_name"
            )

            rows = cursor.fetchall()

            # Map displayed donor choices to their IDs
            self.donor_lookup = {}

            for row in rows:
                display_name = str(row[0]) + " - " + row[1]
                self.donor_lookup[display_name] = row[0]

            self.pledge_donor_combo["values"] = list(
                self.donor_lookup.keys()
            )

            if rows:
                self.pledge_donor_combo.current(0)

        except Exception as error:
            messagebox.showerror(
                "Database Error",
                f"Could not load donors.\n\n{error}"
            )

        finally:
            if cursor is not None:
                cursor.close()

            if connection is not None:
                connection.close()



    def create_pledge(self):

        # Get form values
        selected_donor = self.pledge_donor_combo.get()
        pledge_type = self.pledge_type_combo.get()
        pledge_date_text = self.pledge_date_entry.get().strip()
        slot_date_text = self.slot_date_entry.get().strip()
        amount_text = self.pledged_amount_entry.get().strip()

        # Validate donor and pledge type
        if selected_donor == "" or pledge_type == "":
            messagebox.showwarning(
                "Missing Information",
                "Please select a donor and pledge type."
            )
            return

        donor_id = self.donor_lookup.get(selected_donor)

        if donor_id is None:
            messagebox.showwarning(
                "Invalid Donor",
                "Please select a valid donor."
            )
            return

        # Validate pledge date
        try:
            pledge_date_value = date.fromisoformat(pledge_date_text)

        except ValueError:
            messagebox.showwarning(
                "Invalid Date",
                "Please enter the pledge date as YYYY-MM-DD."
            )
            return

        # Validate optional delivery slot
        slot_date_value = None

        if slot_date_text != "":
            try:
                slot_date_value = datetime.fromisoformat(slot_date_text)

            except ValueError:
                messagebox.showwarning(
                    "Invalid Delivery Slot",
                    "Use this format: YYYY-MM-DD HH:MM"
                )
                return

        # Validate pledged amount
        amount_value = None

        if pledge_type == "Money":

            if amount_text == "":
                messagebox.showwarning(
                    "Missing Amount",
                    "Money pledges must have an amount."
                )
                return

            try:
                amount_value = Decimal(amount_text)

            except InvalidOperation:
                messagebox.showwarning(
                    "Invalid Amount",
                    "Please enter a valid numerical amount."
                )
                return

            if not amount_value.is_finite() or amount_value < 0:
                messagebox.showwarning(
                    "Invalid Amount",
                    "The amount must be a non-negative number."
                )
                return

        elif pledge_type == "Goods":

            if amount_text != "":
                messagebox.showwarning(
                    "Invalid Amount",
                    "Goods pledges must have an empty amount field."
                )
                return

        connection = None
        cursor = None

        try:
            # Connect to SQL Server
            connection = get_connection()
            cursor = connection.cursor()

            # Insert the pledge
            cursor.execute(
                """
                INSERT INTO PLEDGE
                (donor_id, pledge_type, pledge_date, slot_date, pledged_amount)
                VALUES (?, ?, ?, ?, ?)
                """,
                (
                    donor_id,
                    pledge_type,
                    pledge_date_value,
                    slot_date_value,
                    amount_value
                )
            )

            connection.commit()

            messagebox.showinfo(
                "Success",
                "Pledge created successfully!"
            )

            # Clear fields after successful insertion
            self.pledge_type_combo.set("")
            self.slot_date_entry.delete(0, tk.END)
            self.pledged_amount_entry.delete(0, tk.END)

        except Exception as error:

            if connection is not None:
                connection.rollback()

            messagebox.showerror(
                "Database Error",
                f"Could not create pledge.\n\n{error}"
            )

        finally:

            if cursor is not None:
                cursor.close()

            if connection is not None:
                connection.close()

    
    def load_pending_assessments(self):

        connection = None
        cursor = None

        try:
            connection = get_connection()
            cursor = connection.cursor()

            cursor.execute(
                """
                SELECT assessment_id, assessment_date,
                       families_count, location_id
                FROM NEEDS_ASSESSMENT
                WHERE assessment_status = 'Pending'
                ORDER BY assessment_id
                """
            )

            rows = cursor.fetchall()

            self.pending_assessment_lookup = {}

            for row in rows:

                display_text = (
                    "Assessment " + str(row[0])
                    + " | Date: " + str(row[1])
                    + " | Families: " + str(row[2])
                    + " | Location: " + str(row[3])
                )

                self.pending_assessment_lookup[display_text] = row[0]

            self.assessment_combo["values"] = list(
                self.pending_assessment_lookup.keys()
            )

            if rows:
                self.assessment_combo.current(0)
            else:
                self.assessment_combo.set("")

        except Exception as error:
            messagebox.showerror(
                "Database Error",
                f"Could not load pending assessments.\n\n{error}"
            )

        finally:
            if cursor is not None:
                cursor.close()

            if connection is not None:
                connection.close()      

    
    def load_planners(self):

        connection = None
        cursor = None

        try:
            connection = get_connection()
            cursor = connection.cursor()

            cursor.execute(
                """
                SELECT staff_id, staff_name
                FROM STAFF
                WHERE staff_role = ?
                ORDER BY staff_name
                """,
                ("Coalition Planner",)
            )

            rows = cursor.fetchall()

            self.planner_lookup = {}

            for row in rows:

                display_text = str(row[0]) + " - " + row[1]

                self.planner_lookup[display_text] = row[0]

            self.planner_combo["values"] = list(
                self.planner_lookup.keys()
            )

            if rows:
                self.planner_combo.current(0)
            else:
                self.planner_combo.set("")

        except Exception as error:
            messagebox.showerror(
                "Database Error",
                f"Could not load Coalition Planners.\n\n{error}"
            )

        finally:
            if cursor is not None:
                cursor.close()

            if connection is not None:
                connection.close()

    
    def approve_assessment(self):

        selected_assessment = self.assessment_combo.get()
        selected_planner = self.planner_combo.get()

        # Validate selections
        if selected_assessment == "" or selected_planner == "":
            messagebox.showwarning(
                "Missing Information",
                "Please select an assessment and a planner."
            )
            return

        assessment_id = self.pending_assessment_lookup.get(
            selected_assessment
        )

        planner_id = self.planner_lookup.get(
            selected_planner
        )

        if assessment_id is None or planner_id is None:
            messagebox.showwarning(
                "Invalid Selection",
                "Please select valid records."
            )
            return

        # Confirm the decision
        confirm = messagebox.askyesno(
            "Confirm Approval",
            f"Approve assessment {assessment_id}?"
        )

        if not confirm:
            return

        connection = None
        cursor = None

        try:
            connection = get_connection()
            cursor = connection.cursor()

            # Update the assessment
            cursor.execute(
                """
                UPDATE NEEDS_ASSESSMENT
                SET assessment_status = ?,
                    approved_by = ?
                WHERE assessment_id = ?
                  AND assessment_status = 'Pending'
                """,
                ("Approved", planner_id, assessment_id)
            )

            if cursor.rowcount == 1:

                connection.commit()

                messagebox.showinfo(
                    "Success",
                    f"Assessment {assessment_id} approved successfully!"
                )

                # Refresh the pending assessment list
                self.load_pending_assessments()

            else:

                connection.rollback()

                messagebox.showwarning(
                    "Update Failed",
                    "This assessment is no longer pending."
                )

                self.load_pending_assessments()

        except Exception as error:

            if connection is not None:
                connection.rollback()

            messagebox.showerror(
                "Database Error",
                f"Could not approve assessment.\n\n{error}"
            )

        finally:

            if cursor is not None:
                cursor.close()

            if connection is not None:
                connection.close()   

    
    def load_goods_pledges(self):

        connection = None
        cursor = None

        try:
            connection = get_connection()
            cursor = connection.cursor()

            cursor.execute(
                """
                SELECT pledge_id, pledge_date, slot_date
                FROM PLEDGE
                WHERE pledge_type = 'Goods'
                ORDER BY pledge_id DESC
                """
            )

            rows = cursor.fetchall()

            self.goods_pledge_lookup = {}

            for row in rows:

                if row[2] is None:
                    current_slot = "Not scheduled"
                else:
                    current_slot = row[2].strftime("%Y-%m-%d %H:%M:%S")

                display_text = (
                    "Pledge " + str(row[0])
                    + " | Date: " + str(row[1])
                    + " | Current Slot: " + current_slot
                )

                self.goods_pledge_lookup[display_text] = row[0]

            self.goods_pledge_combo["values"] = list(
                self.goods_pledge_lookup.keys()
            )

            if rows:
                self.goods_pledge_combo.current(0)
            else:
                self.goods_pledge_combo.set("")

        except Exception as error:
            messagebox.showerror(
                "Database Error",
                f"Could not load Goods pledges.\n\n{error}"
            )

        finally:
            if cursor is not None:
                cursor.close()

            if connection is not None:
                connection.close()

    
    def update_delivery_slot(self):

        selected_pledge = self.goods_pledge_combo.get()
        new_slot_text = self.new_slot_entry.get().strip()

        # Check that a pledge was selected
        if selected_pledge == "":
            messagebox.showwarning(
                "Missing Information",
                "Please select a Goods pledge."
            )
            return

        pledge_id = self.goods_pledge_lookup.get(
            selected_pledge
        )

        if pledge_id is None:
            messagebox.showwarning(
                "Invalid Selection",
                "Please select a valid Goods pledge."
            )
            return

        # Validate the new delivery slot
        new_slot_value = None

        if new_slot_text != "":
            try:
                new_slot_value = datetime.fromisoformat(
                    new_slot_text
                )

            except ValueError:
                messagebox.showwarning(
                    "Invalid Date",
                    "Please use YYYY-MM-DD HH:MM."
                )
                return

        # Confirm the update
        if new_slot_value is None:
            confirmation_text = (
                "Remove the delivery slot for this pledge?"
            )
        else:
            confirmation_text = (
                f"Change the delivery slot to "
                f"{new_slot_text}?"
            )

        confirm = messagebox.askyesno(
            "Confirm Update",
            confirmation_text
        )

        if not confirm:
            return

        connection = None
        cursor = None

        try:
            connection = get_connection()
            cursor = connection.cursor()

            # Update the selected Goods pledge
            cursor.execute(
                """
                UPDATE PLEDGE
                SET slot_date = ?
                WHERE pledge_id = ?
                  AND pledge_type = 'Goods'
                """,
                (new_slot_value, pledge_id)
            )

            if cursor.rowcount == 1:

                connection.commit()

                messagebox.showinfo(
                    "Success",
                    "Delivery slot updated successfully!"
                )

                self.new_slot_entry.delete(0, tk.END)

                # Refresh the list
                self.load_goods_pledges()

            else:

                connection.rollback()

                messagebox.showwarning(
                    "Update Failed",
                    "The selected pledge could not be updated."
                )

                self.load_goods_pledges()

        except Exception as error:

            if connection is not None:
                connection.rollback()

            messagebox.showerror(
                "Database Error",
                f"Could not update delivery slot.\n\n{error}"
            )

        finally:

            if cursor is not None:
                cursor.close()

            if connection is not None:
                connection.close()                           

# Start the application
app = ReliefLinkApp()
app.mainloop()
