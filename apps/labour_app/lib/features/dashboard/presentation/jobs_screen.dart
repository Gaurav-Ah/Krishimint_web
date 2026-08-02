import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/empty_widget.dart';
import '../../../core/widgets/loading_widget.dart';

import '../models/job_model.dart';
import '../widgets/job_card.dart';
import '../../../providers/job_provider.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}


class _JobsScreenState extends State<JobsScreen>
    with SingleTickerProviderStateMixin {


  late TabController _tabController;


  static const List<JobStatus> _tabStatuses = [
    JobStatus.available,
    JobStatus.applied,
    JobStatus.accepted,
    JobStatus.completed,
  ];


  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: _tabStatuses.length,
      vsync: this,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadJobs();
    });
  }


  Future<void> _loadJobs() async {

    final provider =
        Provider.of<JobProvider>(
          context,
          listen: false,
        );

    await provider.refreshJobs();

  }



  @override
  void dispose() {

    _tabController.dispose();

    super.dispose();
  }



  List<JobModel> _jobsForStatus(
      List<JobModel> jobs,
      JobStatus status,
      ) {

    return jobs
        .where(
          (job) => job.status == status,
        )
        .toList();
  }




  void _onJobTap(JobModel job) {

    Navigator.pushNamed(
      context,
      '/job-details',
      arguments: {
        'jobId': job.id,
      },
    );

  }





  @override
  Widget build(BuildContext context) {


    final provider =
        context.watch<JobProvider>();
        print("Total Jobs: ${provider.jobs.length}");

        for (final job in provider.jobs) {
          print("${job.title} - ${job.status}");
        }


    return Scaffold(

      backgroundColor:
          AppColors.background,


      appBar: AppBar(

        title: Text(
          'Jobs',
          style: AppTextStyles.heading3,
        ),


        bottom: TabBar(

          controller: _tabController,

          isScrollable: true,

          labelColor:
              AppColors.primary,

          unselectedLabelColor:
              AppColors.textSecondary,

          indicatorColor:
              AppColors.primary,


          tabs: const [

            Tab(
              text: 'Available',
            ),

            Tab(
              text: 'Applied',
            ),

            Tab(
              text: 'Accepted',
            ),

            Tab(
              text: 'Completed',
            ),

          ],
        ),
      ),



      body: provider.isLoading

          ? const LoadingWidget()


          : TabBarView(

              controller: _tabController,


              children:

                  _tabStatuses.map(

                    (status) {


                      final jobs = _jobsForStatus(
  provider.jobs,
  status,
);



                      if (jobs.isEmpty) {


                        return RefreshIndicator(

                          onRefresh:
                              provider.refreshJobs,


                          child: ListView(

                            physics:
                                const AlwaysScrollableScrollPhysics(),


                            children: [


                              const SizedBox(
                                height: 100,
                              ),



                              EmptyWidget(

                                icon:
                                    _emptyIconFor(
                                      status,
                                    ),

                                title:
                                    _emptyTitleFor(
                                      status,
                                    ),

                                description:
                                    _emptyDescriptionFor(
                                      status,
                                    ),

                              ),


                            ],
                          ),
                        );

                      }



                      return RefreshIndicator(


                        onRefresh:
                            provider.refreshJobs,


                        child: ListView.separated(


                          padding:
                              const EdgeInsets.all(
                                AppSpacing.lg,
                              ),


                          physics:
                              const AlwaysScrollableScrollPhysics(),



                          itemCount:
                              jobs.length,



                          separatorBuilder:
                              (_, index) =>
                                  const SizedBox(
                                    height:
                                        AppSpacing.sm,
                                  ),



                          itemBuilder:
                              (context,index){


                                return JobCard(

                                  job:
                                      jobs[index],


                                  onTap:
                                      () => _onJobTap(
                                        jobs[index],
                                      ),

                                );


                              },

                        ),
                      );

                    },

                  ).toList(),

            ),
    );
  }




  IconData _emptyIconFor(JobStatus status) {

    switch(status){

      case JobStatus.available:
        return Icons.work_outline;

      case JobStatus.applied:
        return Icons.send_outlined;

      case JobStatus.accepted:
        return Icons.check_circle_outline;

      case JobStatus.completed:
        return Icons.task_alt_outlined;

      case JobStatus.rejected:
        return Icons.cancel_outlined;

    }
  }





  String _emptyTitleFor(JobStatus status){

    switch(status){

      case JobStatus.available:
        return 'No Jobs Available';

      case JobStatus.applied:
        return 'No Applications Yet';

      case JobStatus.accepted:
        return 'No Accepted Jobs';

      case JobStatus.completed:
        return 'No Completed Jobs';

      case JobStatus.rejected:
        return 'No Rejected Jobs';

    }
  }





  String _emptyDescriptionFor(JobStatus status){

    switch(status){

      case JobStatus.available:
        return 'Check back soon for new job postings near you';

      case JobStatus.applied:
        return 'Jobs you apply for will appear here';

      case JobStatus.accepted:
        return 'Accepted jobs will appear here';

      case JobStatus.completed:
        return 'Completed jobs will appear here';

      case JobStatus.rejected:
        return 'Rejected jobs will appear here';

    }
  }

}