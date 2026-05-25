from odoo import models, fields, api
from odoo.exceptions import ValidationError
from datetime import date

class HmsPatient(models.Model):
    _name = 'hms.patient'
    _description = 'Hospital Patient'

    first_name    = fields.Char(string='First Name', required=True)
    last_name     = fields.Char(string='Last Name',  required=True)
    birth_date    = fields.Date(string='Birth Date')
    history       = fields.Html(string='History')
    cr_ratio      = fields.Float(string='CR Ratio')
    blood_type    = fields.Selection([
        ('A+','A+'),('A-','A-'),
        ('B+','B+'),('B-','B-'),
        ('O+','O+'),('O-','O-'),
        ('AB+','AB+'),('AB-','AB-'),
    ], string='Blood Type')
    pcr           = fields.Boolean(string='PCR')
    image         = fields.Image(string='Image')
    address       = fields.Text(string='Address')
    age           = fields.Integer(string='Age', compute='_compute_age', store=True)
    email         = fields.Char(string='Email')
    department_id = fields.Many2one('hms.department', string='Department')
    doctor_ids    = fields.Many2many('hms.doctors', string='Doctors')

    @api.depends('birth_date')
    def _compute_age(self):
        for rec in self:
            if rec.birth_date:
                rec.age = (date.today() - rec.birth_date).days // 365
            else:
                rec.age = 0

    _sql_constraints = [
        ('unique_patient_email', 'UNIQUE(email)', 'This email already exists for another patient')
    ]
