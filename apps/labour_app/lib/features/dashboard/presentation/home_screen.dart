import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/loading_widget.dart';

import '../models/dashboard_model.dart';
import '../models/job_model.dart';

import '../widgets/current_job_card.dart';
import '../widgets/earnings_card.dart';
import '../widgets/nearby_job_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/stats_card.dart';

import '../../../providers/job_provider.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}


class _HomeScreenState extends State<HomeScreen> {


  DashboardModel dashboard = const DashboardModel(
    labourName: "Ramesh Kumar",
    profilePhotoUrl: null,
    todayEarnings: 850,
    nearbyJobsCount: 12,
    hasActiveJob: false,
    activeJobTitle: null,
    activeJobId: null,
    unreadNotificationsCount: 3,
    rating: 4.6,
  );


  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      if (!mounted) return;
      context.read<JobProvider>().fetchJobs();
    });

  }



  void navigate(String route){

    Navigator.pushNamed(
      context,
      route,
    );

  }



  @override
  Widget build(BuildContext context) {


    final jobProvider = context.watch<JobProvider>();


    if(jobProvider.isLoading){

      return const Scaffold(

        backgroundColor: AppColors.background,

        body: LoadingWidget(
          message: "Loading Dashboard...",
        ),

      );

    }



    List<JobModel> jobs = jobProvider.jobs;



    return Scaffold(

      backgroundColor: AppColors.background,


      body: RefreshIndicator(

        color: AppColors.primary,

        onRefresh: () async{

          await context.read<JobProvider>().refreshJobs();

        },


        child: ListView(

          padding: EdgeInsets.all(
            AppSpacing.lg,
          ),


          children: [


            // Earnings

            EarningsCard(

              amount: dashboard.todayEarnings,

              onTap: (){

                navigate('/earnings');

              },

            ),



            SizedBox(
              height: AppSpacing.lg,
            ),




            // Stats

            Row(

              children: [


                Expanded(

                  child: StatsCard(

                    icon: Icons.work_outline,

                    label: "Nearby Jobs",

                    value: jobs.length.toString(),

                  ),

                ),



                SizedBox(
                  width: AppSpacing.sm,
                ),



                Expanded(

                  child: StatsCard(

                    icon: Icons.star_outline,

                    label: "Rating",

                    value: dashboard.rating.toString(),

                    iconColor: AppColors.warning,

                  ),

                )


              ],

            ),




            SizedBox(
              height: AppSpacing.lg,
            ),





            // Current Job

            if(jobProvider.selectedJob != null)

              Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [


                  Text(

                    "Current Job",

                    style: AppTextStyles.heading3,

                  ),



                  SizedBox(
                    height: AppSpacing.sm,
                  ),



                  CurrentJobCard(

                    job: jobProvider.selectedJob!,

                    onViewDetails: (){

                      navigate('/job-details');

                    },

                  ),


                ],

              ),




            SizedBox(
              height: AppSpacing.lg,
            ),






            // Nearby Jobs


            Row(

              mainAxisAlignment: MainAxisAlignment.spaceBetween,


              children: [


                Text(

                  "Nearby Jobs",

                  style: AppTextStyles.heading3,

                ),



                TextButton(

                  onPressed: (){

                    navigate('/browse-jobs');

                  },


                  child: Text(

                    "See All",

                    style: AppTextStyles.bodyMedium.copyWith(

                      color: AppColors.primary,

                    ),

                  ),

                )


              ],

            ),





            SizedBox(
              height: AppSpacing.sm,
            ),





            SizedBox(

              height: 150,


              child:

              jobs.isEmpty


                  ?

              Center(

                child: Text(

                  "No Jobs Available",

                  style: AppTextStyles.bodySmall,

                ),

              )



                  :

              ListView.builder(

                scrollDirection: Axis.horizontal,

                itemCount: jobs.length,


                itemBuilder: (context,index){


                  final job = jobs[index];



                  return Padding(

                    padding: EdgeInsets.only(

                      right: AppSpacing.sm,

                    ),


                    child: NearbyJobCard(

                      job: job,


                      onTap: (){


                        context
                            .read<JobProvider>()
                            .fetchJobDetails(job.id);



                        navigate('/job-details');


                      },

                    ),

                  );


                },

              ),


            ),





            SizedBox(

              height: AppSpacing.lg,

            ),





            // Quick Actions


            Text(

              "Quick Actions",

              style: AppTextStyles.heading3,

            ),




            SizedBox(

              height: AppSpacing.sm,

            ),




            Row(

              children: [


                Expanded(

                  child: QuickActionCard(

                    icon: Icons.work,

                    label: "Browse\nJobs",

                    onTap: (){

                      navigate('/browse-jobs');

                    },

                  ),

                ),



                SizedBox(
                  width: AppSpacing.sm,
                ),




                Expanded(

                  child: QuickActionCard(

                    icon: Icons.assignment,

                    label: "My\nJobs",

                    onTap: (){

                      navigate('/my-jobs');

                    },

                  ),

                ),




                SizedBox(
                  width: AppSpacing.sm,
                ),




                Expanded(

                  child: QuickActionCard(

                    icon: Icons.wallet,

                    label: "Earnings",

                    onTap: (){

                      navigate('/earnings');

                    },

                  ),

                ),




                SizedBox(
                  width: AppSpacing.sm,
                ),




                Expanded(
                  child: QuickActionCard(
                    icon: Icons.person,
                    label: "Profile",
                    onTap: (){
                      navigate('/profile');
                    },
                  ),
                ),
              ],
            ),

            SizedBox(
              height: AppSpacing.lg,
            ),

            // Welfare & Schemes Feature Banner
            InkWell(
              onTap: () {
                navigate('/schemes');
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1B4332), Color(0xFF2D6A4F)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1B4332).withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shield_outlined,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Worker Welfare & Schemes',
                                style: AppTextStyles.heading3.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE59819),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'NEW',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Insurance, safety kits & skill training benefits',
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.white70,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(
              height: AppSpacing.lg,
            ),
          ],
        ),
      ),
    );


  }

}