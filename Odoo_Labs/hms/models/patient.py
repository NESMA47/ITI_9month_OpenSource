from odoo import models, fields
from datetime import date

class HmsPatient(models.Model):
    _name = 'hms.patient'
    _description = 'Hospital Patient'

    first_name = fields.Char(string='First Name', required=True)
    last_name  = fields.Char(string='Last Name',  required=True)
    birth_date = fields.Date(string='Birth Date')
    history    = fields.Html(string='History')
    cr_ratio   = fields.Float(string='CR Ratio')
    blood_type = fields.Selection([
        ('A+', 'A+'), ('A-', 'A-'),
        ('B+', 'B+'), ('B-', 'B-'),
        ('O+', 'O+'), ('O-', 'O-'),
        ('AB+','AB+'),('AB-','AB-'),
    ], string='Blood Type')
    pcr     = fields.Boolean(string='PCR')
    image   = fields.Image(string='Image')
    address = fields.Text(string='Address')
    age = fields.Integer(string='Age')
