# Environmental Engineering Services

This project implements a comprehensive environmental remediation workflow from initial site assessment through construction completion. Engineering firms can manage contaminated site cleanup projects with full regulatory compliance tracking and stakeholder coordination.

## Project Workflow

Project managers register contaminated sites with location details and contamination types, assigning client principals for approval workflows. Site investigations get logged with findings and risk assessments - multiple investigations can be conducted per site as cleanup progresses. Engineers submit remediation designs specifying their technical approach and timeline estimates. Clients review and approve designs before work begins.

Regulatory permits track issuing agencies, validity periods, and current status. Project managers register permits as they're obtained from EPA, state agencies, and local authorities. Construction oversight reports document progress percentages and compliance status throughout remediation work. The contract validates that progress never exceeds 100%.

## Technical Details

Using separate nonces for sites and designs since they increment independently. Composite keys for investigations, permits, and oversight reports allow unlimited entries per site. The approval workflow separates project manager and client roles - managers submit designs but only clients can approve them. Status strings provide flexibility for custom project phases beyond the default investigation state.
