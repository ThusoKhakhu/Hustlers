export interface ServiceListing {
  id: string; name: string; category: string; provider: string;
  area: string; price: string; rating: string; reviews: number; description: string;
}
export const SERVICE_LISTINGS: ServiceListing[] = [
  { id: 'garden-care', name: 'Garden care and lawn mowing', category: 'Gardening', provider: 'Thabo Mokoena', area: 'Soweto', price: 'From R180', rating: '4.9', reviews: 18, description: 'Regular lawn care, weeding, pruning and seasonal garden clean-ups for homes and small businesses.' },
  { id: 'home-cleaning', name: 'Home cleaning', category: 'Cleaning', provider: 'Lerato Ndlovu', area: 'Randburg', price: 'From R220', rating: '4.8', reviews: 24, description: 'Careful home cleaning with flexible once-off and weekly appointments.' },
  { id: 'plumbing-repairs', name: 'Plumbing repairs', category: 'Plumbing', provider: 'Sipho Dlamini', area: 'Johannesburg', price: 'From R300', rating: '4.9', reviews: 31, description: 'Help with leaking taps, blocked drains and everyday household plumbing repairs.' },
  { id: 'maths-tutoring', name: 'Maths tutoring', category: 'Tutoring', provider: 'Ayesha Khan', area: 'Fourways', price: 'From R200 / hour', rating: '5.0', reviews: 12, description: 'Patient high school maths tutoring, with lessons shaped around each learner.' },
  { id: 'pet-sitting', name: 'Pet sitting and dog walking', category: 'Pet sitting', provider: 'Naledi Khumalo', area: 'Melville', price: 'From R120', rating: '4.9', reviews: 16, description: 'Friendly, dependable care for your pets at home or out on a neighbourhood walk.' },
];
