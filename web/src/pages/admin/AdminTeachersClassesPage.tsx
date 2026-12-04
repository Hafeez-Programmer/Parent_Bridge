import React, { useCallback, useEffect, useMemo, useState } from 'react';
import {
  Badge,
  Button,
  DataTable,
  Icon,
  MetricCard,
  PageHeader,
  SearchInput,
  SelectInput,
  TableBody,
  TableHead,
  TableHeaderCell,
  TableRow,
} from '../../components/ui';
import { supabase, type ClassRow, type ProfileRow } from '../../lib/supabase';

interface ClassWithMeta extends ClassRow {
  studentsCount: number;
  teacherName: string;
}

interface TeacherWithClasses extends ProfileRow {
  assignedClasses: ClassWithMeta[];
}

export const AdminTeachersClassesPage: React.FC = () => {
  const [teachers, setTeachers] = useState<ProfileRow[]>([]);
  const [classes, setClasses] = useState<ClassWithMeta[]>([]);
  const [loading, setLoading] = useState(true);
  const [busyKey, setBusyKey] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const [viewMode, setViewMode] = useState<'by-teacher' | 'by-class'>(
    'by-teacher',
  );
  const [search, setSearch] = useState('');
  const [assignmentFilter, setAssignmentFilter] = useState('All');

  // Inline class assignment per teacher
  const [assigningTeacherId, setAssigningTeacherId] = useState<string | null>(
    null,
  );
  const [selectedClassId, setSelectedClassId] = useState('');

  const loadData = useCallback(async () => {
    setError(null);
    const [teachRes, clsRes, studRes] = await Promise.all([
      supabase
        .from('profiles')
        .select('*')
        .eq('role', 'teacher')
        .order('full_name'),
      supabase.from('classes').select('*').order('name').order('section'),
      supabase.from('students').select('id, class_id'),
    ]);

    if (teachRes.error) setError(teachRes.error.message);
    if (clsRes.error) setError(clsRes.error.message);
    if (studRes.error) setError(studRes.error.message);

    const teacherRows = (teachRes.data ?? []) as ProfileRow[];
    setTeachers(teacherRows);
    const teacherMap = new Map(teacherRows.map((t) => [t.id, t.full_name]));

    const studentCounts = new Map<string, number>();
    for (const s of (studRes.data ?? []) as Array<{
      id: string;
      class_id: string;
    }>) {
      studentCounts.set(s.class_id, (studentCounts.get(s.class_id) ?? 0) + 1);
    }

    const classRows = ((clsRes.data ?? []) as ClassRow[]).map((c) => ({
      ...c,
      studentsCount: studentCounts.get(c.id) ?? 0,
      teacherName: c.teacher_id
        ? teacherMap.get(c.teacher_id) ?? 'Assigned'
        : 'Unassigned',
    }));
    setClasses(classRows);
    setLoading(false);
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const teacherViews = useMemo<TeacherWithClasses[]>(() => {
    const byTeacher = new Map<string, ClassWithMeta[]>();
    for (const cls of classes) {
      if (!cls.teacher_id) continue;
      const list = byTeacher.get(cls.teacher_id) ?? [];
      list.push(cls);
      byTeacher.set(cls.teacher_id, list);
    }
    return teachers.map((t) => ({
      ...t,
      assignedClasses: byTeacher.get(t.id) ?? [],
    }));
  }, [teachers, classes]);

  const filteredTeachers = useMemo(() => {
    const q = search.trim().toLowerCase();
    return teacherViews.filter((t) => {
      const matchesFilter =
        assignmentFilter === 'All' ||
        (assignmentFilter === 'Assigned' && t.assignedClasses.length > 0) ||
        (assignmentFilter === 'Unassigned' && t.assignedClasses.length === 0);

      const matchesQuery =
        !q ||
        t.full_name.toLowerCase().includes(q) ||
        t.email.toLowerCase().includes(q) ||
        t.assignedClasses.some((c) =>
          `${c.name}-${c.section}`.toLowerCase().includes(q),
        );

      return matchesFilter && matchesQuery;
    });
  }, [teacherViews, search, assignmentFilter]);

  const filteredClasses = useMemo(() => {
    const q = search.trim().toLowerCase();
    return classes.filter((c) => {
      const matchesFilter =
        assignmentFilter === 'All' ||
        (assignmentFilter === 'Assigned' && Boolean(c.teacher_id)) ||
        (assignmentFilter === 'Unassigned' && !c.teacher_id);

      const matchesQuery =
        !q ||
        `${c.name}-${c.section}`.toLowerCase().includes(q) ||
        c.teacherName.toLowerCase().includes(q);

      return matchesFilter && matchesQuery;
    });
  }, [classes, search, assignmentFilter]);

  const assignedClassCount = useMemo(
    () => classes.filter((c) => Boolean(c.teacher_id)).length,
    [classes],
  );

  const handleAssignClass = async (
    classId: string,
    teacherId: string | null,
    key: string,
  ) => {
    setError(null);
    setBusyKey(key);
    const { error: updErr } = await supabase
      .from('classes')
      .update({ teacher_id: teacherId })
      .eq('id', classId);
    setBusyKey(null);

    if (updErr) {
      setError(updErr.message);
      return;
    }

    setAssigningTeacherId(null);
    setSelectedClassId('');
    await loadData();
  };

  const handleUnassignFromTeacher = async (
    teacher: TeacherWithClasses,
    cls: ClassWithMeta,
  ) => {
    const confirmed = window.confirm(
      `Unassign Class ${cls.name}-${cls.section} from ${teacher.full_name}?`,
    );
    if (!confirmed) return;
    await handleAssignClass(cls.id, null, `unassign-${cls.id}`);
  };

  return (
    <div>
      <PageHeader
        title="Teachers & Classes"
        subtitle="See which class is assigned to which teacher and manage assignments."
        actions={
          <div className="inline-flex rounded-md border border-light-outline-variant dark:border-dark-outline-variant bg-light-surface dark:bg-dark-surface p-0.5">
            <button
              type="button"
              onClick={() => setViewMode('by-teacher')}
              className={`px-3 py-1.5 rounded font-label text-label-md transition-colors ${
                viewMode === 'by-teacher'
                  ? 'bg-light-primary text-light-on-primary dark:bg-dark-primary-container dark:text-dark-on-primary-container'
                  : 'text-light-on-surface-variant dark:text-dark-on-surface-variant hover:bg-light-surface-container-low dark:hover:bg-dark-surface-container'
              }`}
            >
              By Teacher
            </button>
            <button
              type="button"
              onClick={() => setViewMode('by-class')}
              className={`px-3 py-1.5 rounded font-label text-label-md transition-colors ${
                viewMode === 'by-class'
                  ? 'bg-light-primary text-light-on-primary dark:bg-dark-primary-container dark:text-dark-on-primary-container'
                  : 'text-light-on-surface-variant dark:text-dark-on-surface-variant hover:bg-light-surface-container-low dark:hover:bg-dark-surface-container'
              }`}
            >
              By Class
            </button>
          </div>
        }
      />

      {error && (
        <div className="mb-gutter-md rounded-md border border-light-error bg-light-error-container text-light-on-error-container px-gutter-md py-gutter-sm font-body text-body-md">
          {error}
        </div>
      )}

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-gutter-md mb-gutter-lg">
        <MetricCard
          label="Total Teachers"
          value={teachers.length}
          icon="co_present"
          tone="primary"
        />
        <MetricCard
          label="Total Classes"
          value={classes.length}
          icon="menu_book"
          tone="lavender"
        />
        <MetricCard
          label="Assigned Classes"
          value={assignedClassCount}
          icon="check_circle"
          tone="success"
        />
        <MetricCard
          label="Unassigned Classes"
          value={classes.length - assignedClassCount}
          icon="warning"
          tone="warning"
        />
      </div>

      <div className="flex flex-col sm:flex-row gap-gutter-sm mb-gutter-md">
        <div className="flex-1">
          <SearchInput
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder={
              viewMode === 'by-teacher'
                ? 'Search by teacher name, email, or class...'
                : 'Search by class name, section, or teacher...'
            }
            aria-label="Search teachers and classes"
          />
        </div>
        <div className="w-full sm:w-52">
          <SelectInput
            value={assignmentFilter}
            onChange={(e) => setAssignmentFilter(e.target.value)}
            aria-label="Filter by assignment status"
          >
            <option value="All">All</option>
            <option value="Assigned">Assigned only</option>
            <option value="Unassigned">Unassigned only</option>
          </SelectInput>
        </div>
      </div>

      {viewMode === 'by-teacher' ? (
        <DataTable>
          <TableHead>
            <tr>
              <TableHeaderCell>Teacher</TableHeaderCell>
              <TableHeaderCell>Status</TableHeaderCell>
              <TableHeaderCell>Assigned Classes</TableHeaderCell>
              <TableHeaderCell className="text-right">Manage</TableHeaderCell>
            </tr>
          </TableHead>
          <TableBody>
            {loading ? (
              <TableRow>
                <td
                  colSpan={4}
                  className="px-gutter-md py-gutter-lg text-center font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant"
                >
                  Loading teachers and classes...
                </td>
              </TableRow>
            ) : filteredTeachers.length === 0 ? (
              <TableRow>
                <td
                  colSpan={4}
                  className="px-gutter-md py-gutter-lg text-center font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant"
                >
                  No teachers match the current filter.
                </td>
              </TableRow>
            ) : (
              filteredTeachers.map((teacher) => {
                const isAssigning = assigningTeacherId === teacher.id;
                const assignableClasses = classes.filter(
                  (c) => c.teacher_id !== teacher.id,
                );

                return (
                  <TableRow key={teacher.id}>
                    <td className="px-gutter-md py-gutter-sm align-top">
                      <div className="font-title text-title-md text-light-on-surface dark:text-dark-on-surface">
                        {teacher.full_name}
                      </div>
                      <div className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
                        {teacher.email}
                      </div>
                    </td>
                    <td className="px-gutter-md py-gutter-sm align-top">
                      <Badge variant={teacher.is_active ? 'success' : 'error'}>
                        {teacher.is_active ? 'Active' : 'Inactive'}
                      </Badge>
                    </td>
                    <td className="px-gutter-md py-gutter-sm align-top">
                      {teacher.assignedClasses.length === 0 ? (
                        <span className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
                          No classes assigned
                        </span>
                      ) : (
                        <div className="flex flex-wrap gap-gutter-xs">
                          {teacher.assignedClasses.map((cls) => (
                            <div
                              key={cls.id}
                              className="inline-flex items-center gap-gutter-xs rounded-md border border-light-outline-variant dark:border-dark-outline-variant bg-light-surface-container-low dark:bg-dark-surface-container px-gutter-sm py-1"
                            >
                              <span className="font-label text-label-md text-light-on-surface dark:text-dark-on-surface">
                                Class {cls.name}-{cls.section}
                              </span>
                              <span className="font-label text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant tabular-nums">
                                ({cls.studentsCount} students)
                              </span>
                              <button
                                type="button"
                                disabled={busyKey === `unassign-${cls.id}`}
                                onClick={() =>
                                  handleUnassignFromTeacher(teacher, cls)
                                }
                                className="inline-flex items-center rounded p-0.5 text-light-error hover:bg-light-error-container dark:text-dark-error dark:hover:bg-dark-error-container transition-colors disabled:opacity-50"
                                title={`Unassign Class ${cls.name}-${cls.section}`}
                              >
                                <Icon name="close" className="text-[16px]" />
                              </button>
                            </div>
                          ))}
                        </div>
                      )}

                      {isAssigning && (
                        <div className="mt-gutter-sm flex items-center gap-gutter-xs flex-wrap">
                          <div className="min-w-[220px] flex-1">
                            <SelectInput
                              value={selectedClassId}
                              onChange={(e) => setSelectedClassId(e.target.value)}
                              aria-label="Select class to assign"
                            >
                              <option value="">Select a class...</option>
                              {assignableClasses.map((c) => (
                                <option key={c.id} value={c.id}>
                                  Class {c.name}-{c.section} (
                                  {c.teacher_id
                                    ? `Currently: ${c.teacherName}`
                                    : 'Unassigned'}
                                  )
                                </option>
                              ))}
                            </SelectInput>
                          </div>
                          <Button
                            variant="primary"
                            disabled={
                              !selectedClassId ||
                              busyKey === `assign-${teacher.id}`
                            }
                            onClick={() =>
                              handleAssignClass(
                                selectedClassId,
                                teacher.id,
                                `assign-${teacher.id}`,
                              )
                            }
                          >
                            Assign
                          </Button>
                          <Button
                            variant="secondary"
                            onClick={() => {
                              setAssigningTeacherId(null);
                              setSelectedClassId('');
                            }}
                          >
                            Cancel
                          </Button>
                        </div>
                      )}
                    </td>
                    <td className="px-gutter-md py-gutter-sm align-top text-right">
                      <Button
                        variant="secondary"
                        icon="add"
                        onClick={() => {
                          setAssigningTeacherId(isAssigning ? null : teacher.id);
                          setSelectedClassId('');
                        }}
                      >
                        {isAssigning ? 'Close' : 'Assign Class'}
                      </Button>
                    </td>
                  </TableRow>
                );
              })
            )}
          </TableBody>
        </DataTable>
      ) : (
        <DataTable>
          <TableHead>
            <tr>
              <TableHeaderCell>Class</TableHeaderCell>
              <TableHeaderCell>Students</TableHeaderCell>
              <TableHeaderCell>Assigned Teacher</TableHeaderCell>
              <TableHeaderCell className="text-right">
                Reassign Teacher
              </TableHeaderCell>
            </tr>
          </TableHead>
          <TableBody>
            {loading ? (
              <TableRow>
                <td
                  colSpan={4}
                  className="px-gutter-md py-gutter-lg text-center font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant"
                >
                  Loading classes...
                </td>
              </TableRow>
            ) : filteredClasses.length === 0 ? (
              <TableRow>
                <td
                  colSpan={4}
                  className="px-gutter-md py-gutter-lg text-center font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant"
                >
                  No classes match the current filter.
                </td>
              </TableRow>
            ) : (
              filteredClasses.map((cls) => (
                <TableRow key={cls.id}>
                  <td className="px-gutter-md py-gutter-sm font-title text-title-md text-light-on-surface dark:text-dark-on-surface">
                    Class {cls.name}-{cls.section}
                  </td>
                  <td className="px-gutter-md py-gutter-sm font-body text-body-md tabular-nums">
                    {cls.studentsCount}
                  </td>
                  <td className="px-gutter-md py-gutter-sm">
                    <Badge variant={cls.teacher_id ? 'success' : 'warning'}>
                      {cls.teacherName}
                    </Badge>
                  </td>
                  <td className="px-gutter-md py-gutter-sm text-right">
                    <div className="inline-flex items-center gap-gutter-xs">
                      <div className="w-52 text-left">
                        <SelectInput
                          value={cls.teacher_id ?? ''}
                          disabled={busyKey === `class-${cls.id}`}
                          onChange={(e) =>
                            handleAssignClass(
                              cls.id,
                              e.target.value || null,
                              `class-${cls.id}`,
                            )
                          }
                          aria-label={`Assign teacher for Class ${cls.name}-${cls.section}`}
                        >
                          <option value="">Unassigned</option>
                          {teachers.map((t) => (
                            <option key={t.id} value={t.id}>
                              {t.full_name}
                            </option>
                          ))}
                        </SelectInput>
                      </div>
                    </div>
                  </td>
                </TableRow>
              ))
            )}
          </TableBody>
        </DataTable>
      )}
    </div>
  );
};
